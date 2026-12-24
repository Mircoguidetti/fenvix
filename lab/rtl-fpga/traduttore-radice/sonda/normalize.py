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
        header = toks[code[k]] == "(" and k > 2 and toks[code[k - 1]] == "#" and toks[code[k - 3]] in ("module", "macromodule", "interface", "program", "automatic", "static")   # #(P = '1), without the word parameter
        if toks[code[k]] not in ("parameter", "localparam") and not header:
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


def items(toks, code, k):
    """k is the place of an opening bracket: ([[places of the tokens of one item], ...], the place after the closing one)"""
    out, depth, k = [[]], 1, k + 1
    while k < len(code):
        t = toks[code[k]]; depth += (t in ("(", "[", "{")) - (t in (")", "]", "}")); k += 1
        if not depth: break
        if t == "," and depth == 1: out.append([])
        else: out[-1].append(code[k - 1])
    return out, k


def one_bit_overrides(text):
    """`child #(.P('1)) u(...)` where child declares P without a type: P takes the type of the new value, one bit for the standard and for Verilator,
    32 bits for circt-verilog. Writes 1'b1 instead. With a type, '1 stays: it fills all its bits."""
    if not re.search(r"'[01xzXZ]", text): return text
    toks = [m.group(0) for m in TOKEN.finditer(text)]; code = [i for i, t in enumerate(toks) if not t.isspace()]
    at = lambda k: toks[code[k]] if k < len(code) else ""   # noqa: E731
    known, module, k = {}, None, 0   # module -> [(parameter, True if it has no type)]

    def declare(parts, plain, constant):
        for part in parts:
            words = [toks[i] for i in part]
            if words and words[0] in ("parameter", "localparam"): constant = words[0] == "localparam"; words = words[1:]; plain = None
            end = words.index("=") if "=" in words else len(words); head = words[:end]
            while head and head[-1] == "]":   # NAME [3:0] = ...: not a scalar
                while head and head.pop() != "[": pass
            if plain is None or len(head) > 1: plain = len(head) == 1 and end == len(head)
            if head and not constant: known[module].append((head[-1], plain and len(head) == 1))
    while k < len(code):
        if at(k) in ("module", "macromodule", "interface"):
            k += 1
            while at(k) in ("automatic", "static"): k += 1
            module = at(k); known[module] = []; k += 1
            while at(k) == "import":
                while k < len(code) and at(k) != ";": k += 1
                k += 1
            if at(k) == "#" and at(k + 1) == "(": parts, k = items(toks, code, k + 1); declare(parts, None, False)
            continue
        if at(k) == "parameter" and module is not None:   # in the body: up to the semicolon
            start = k
            while k < len(code) and at(k) != ";": k += 1
            parts, depth = [[]], 0
            for i in code[start:k]:
                depth += (toks[i] in ("(", "[", "{")) - (toks[i] in (")", "]", "}"))
                if toks[i] == "," and not depth: parts.append([])
                else: parts[-1].append(i)
            declare(parts, None, False)
        if at(k) in ("endmodule", "endinterface"): module = None
        k += 1
    for k in range(len(code)):
        if at(k) not in known or at(k + 1) != "#" or at(k + 2) != "(" or at(k - 1) in ("module", "macromodule", "interface", "automatic", "static"): continue
        for n, part in enumerate(items(toks, code, k + 2)[0]):
            words = [i for i in part if toks[i] not in "()"]
            if len(words) == 3 and toks[words[0]] == ".": free = dict(known[at(k)]).get(toks[words[1]])
            elif len(words) == 1: free = n < len(known[at(k)]) and known[at(k)][n][1]
            else: continue
            if free and re.fullmatch(r"'[01xzXZ]", toks[words[-1]]): toks[words[-1]] = "1'b" + toks[words[-1]][1]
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


def without_unique(text):
    """every change but the one of `unique if`"""
    return separate_colon_plus(one_bit_overrides(one_bit_parameters(real_only(drop_case_attributes(drop_line_directives(text))))))


def real_only(text):
    """Verilator computes a shortreal with 64 bits, like a real; circt-verilog with 32"""
    return "".join("real" if t == "shortreal" else t for t in (m.group(0) for m in TOKEN.finditer(text)))


def single_text(text): return unique_if.explicit_check(without_unique(text), TOKEN)
