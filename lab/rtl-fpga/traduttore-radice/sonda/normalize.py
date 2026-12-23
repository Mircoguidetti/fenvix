"""Rewrites, on the single text that both Verilator and circt-verilog read, the few forms whose width the two programs choose differently.
The text keeps its lines; the reference model is always built from the customer's original files."""
import re

TOKEN = re.compile(r'\s+|"(?:\\.|[^"\\])*"|\\\S+|[A-Za-z_][\w$]*|(?:\d[\d_]*\s*)?\'\s*[sS]?[bodhBODH]\s*[\w?]+|\'[01xzXZ]|\d[\w.]*|.', re.S)


def one_bit_parameters(text):
    """`localparam P = '1;` has no type: P is one bit for the standard and for Verilator, 32 bits for circt-verilog. Writes 1'b1 instead."""
    toks = [m.group(0) for m in TOKEN.finditer(text)]
    code = [i for i, t in enumerate(toks) if not t.isspace()]
    k = 0
    while k < len(code):
        if toks[code[k]] not in ("parameter", "localparam"):
            k += 1; continue
        k += 1
        while k + 1 < len(code) and re.match(r"[A-Za-z_\\]", toks[code[k]]) and toks[code[k + 1]] == "=":   # NAME = value: no type written
            k += 2; start, depth = k, 0
            while k < len(code) and (depth or toks[code[k]] not in (",", ";", ")")):
                depth += (toks[code[k]] in "([{") - (toks[code[k]] in ")]}"); k += 1
            value = [i for i in code[start:k] if toks[i] not in "()"]
            if len(value) == 1 and re.fullmatch(r"'[01xzXZ]", toks[value[0]]): toks[value[0]] = "1'b" + toks[value[0]][1]
            if k >= len(code) or toks[code[k]] != ",": break
            k += 1
    return "".join(toks)
