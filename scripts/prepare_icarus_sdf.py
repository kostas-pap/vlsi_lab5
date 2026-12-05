#!/usr/bin/env python3
"""Convert OpenSTA SDF into unconditional per-arc delay envelopes for Icarus."""
import argparse
from pathlib import Path
import re


def parse(text):
    # Read the SDF parentheses as nested lists.
    stack = [[]]
    for token in re.findall(r'"(?:[^"\\]|\\.)*"|[()]|[^\s()]+', text):
        if token == "(":
            stack.append([])
        elif token == ")":
            if len(stack) == 1:
                raise ValueError("Unbalanced SDF")
            node = stack.pop()
            stack[-1].append(node)
        else:
            stack[-1].append(token)
    if len(stack) != 1 or len(stack[0]) != 1:
        raise ValueError("Unbalanced SDF")
    return stack[0][0]


def render(node):
    if isinstance(node, str):
        return node
    return "(" + " ".join(render(child) for child in node) + ")"


def paths(node):
    if isinstance(node, list):
        if node and node[0] == "IOPATH":
            yield node
        else:
            for child in node:
                yield from paths(child)


def convert(source, destination):
    sdf = parse(source.read_text())
    cells, arcs = 0, 0
    retained = []
    for cell in sdf[1:]:
        if not isinstance(cell, list) or cell[0] != "CELL":
            retained.append(cell)
            continue
        metadata = [child for child in cell[1:] if child[0] in ("CELLTYPE", "INSTANCE")]
        cell_type = metadata[0][1].strip('"')
        envelope = {}
        for arc in paths(cell):
            start = arc[1]
            # Match the active clock edge in the flip-flop and latch models.
            if start == "CLK":
                if cell_type.startswith(("DFFL", "SDFL", "DLL")):
                    start = ["negedge", "CLK"]
                elif cell_type.startswith(("DFF", "SDFH", "DHL")):
                    start = ["posedge", "CLK"]
            key = (render(start), arc[2])
            # Max over min/typ/max and all conditions, independently for rise/fall.
            values = [max(float(v) for v in delay[0].split(":") if v) for delay in arc[3:5]]
            if len(values) == 1:
                values *= 2
            previous = envelope.get(key, [0.0, 0.0])
            envelope[key] = [max(a, b, 0.0) for a, b in zip(previous, values)]
        if not envelope:
            continue
        delays = ["ABSOLUTE"]
        for (start, end), values in envelope.items():
            delays.append(["IOPATH", parse(start) if start.startswith("(") else start, end,
                           *[[f"{value:.3f}:{value:.3f}:{value:.3f}"] for value in values]])
        # Zero ideal-wire INTERCONNECT and timing checks stay in the native STA SDF.
        cell[:] = ["CELL", *metadata, ["DELAY", delays]]
        retained.append(cell)
        cells += 1
        arcs += len(envelope)
    # Write the original SDF header followed by the simplified cell delays.
    destination.write_text(f"({sdf[0]}\n" + "\n".join(map(render, retained)) + "\n)\n")
    print(f"Teaching SDF: {cells} cells, {arcs} unconditional paths -> {destination}")


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("source", type=Path)
    parser.add_argument("destination", type=Path)
    args = parser.parse_args()
    convert(args.source, args.destination)
