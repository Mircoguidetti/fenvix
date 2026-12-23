"""Rewrites, on the single text that both Verilator and circt-verilog read, the few forms whose width the two programs choose differently.
The text keeps its lines; the reference model is always built from the customer's original files."""
import re

import unique_if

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


def separate_colon_plus(text):
    """`c?a:+b`: Verilator reads `:+` as one token and goes back by one character, so every later column of that line is one too high. A space avoids it."""
    toks = [m.group(0) for m in TOKEN.finditer(text)]
    return "".join(": " if t == ":" and toks[i + 1:i + 2] == ["+"] else t for i, t in enumerate(toks))


PIECES = re.compile(r'"(?:\\.|[^"\\\n])*"|/\*.*?\*/|//[^\n]*|\(\*(?!\s*\))(.*?)\*\)', re.S)


def drop_case_attributes(text):
    """`(* full_case *)` and `(* parallel_case *)` are for synthesis: simulators ignore them, circt-verilog does not. They become spaces."""
    def change(m):
        if m.group(1) is None: return m.group(0)
        items = m.group(1).split(",")
        keep = [x for x in items if x.split("=")[0].strip() not in ("full_case", "parallel_case")]
        if len(keep) == len(items): return m.group(0)
        new = "(*" + ",".join(keep) + "*)" if keep else ""
        lines = m.group(0).count("\n") - new.count("\n")
        return new + "\n" * lines + ("" if lines else " " * (len(m.group(0)) - len(new)))
    return PIECES.sub(change, text)


def drop_line_directives(text):
    """A `line of the customer changes the line numbers both programs report, and the text at that number is no longer the right one. In the
    single text macros are already expanded, so nothing else depends on it."""
    return re.sub(r'"(?:\\.|[^"\\\n])*"|`line\s+\d+\s+"(?:\\.|[^"\\\n])*"(?:[ \t]+\d+)?', lambda m: "" if m.group(0)[0] == "`" else m.group(0), text)


def single_text(text):
    return separate_colon_plus(unique_if.explicit_check(one_bit_parameters(drop_case_attributes(drop_line_directives(text))), TOKEN))
