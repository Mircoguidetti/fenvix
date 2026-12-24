"""`unique if` and `unique0 if` where two conditions are true together. The standard leaves the result open; Verilator (V3Assert.cpp, visit(AstIf)) then
runs no branch at all, circt-verilog runs the first true one. The single text writes the check of Verilator in plain Verilog:
`unique if (A) x; else if (B) y;` becomes `if (!$onehot0({|(B), |(A)})) ; else if (A) x; else if (B) y;`."""
import re

WORDS = ("unique", "unique0", "priority")


class Reader:
    """walks over the statements of a text cut in tokens (spaces left out)"""
    def __init__(self, tokens): self.t = tokens

    def at(self, k): return self.t[k] if k < len(self.t) else ""

    def stop(self, why): raise ValueError(f"unique if: {why}")

    def closed(self, k):
        """k is an opening bracket; the place after the closing one"""
        depth = 0
        while k < len(self.t):
            depth += (self.t[k] in "([{") - (self.t[k] in ")]}"); k += 1
            if not depth: return k
        self.stop("bracket without its end")

    def block(self, k, first, last):
        depth = 0
        while k < len(self.t):
            depth += (self.t[k] in first) - (self.t[k] in last); k += 1
            if not depth: return k + 2 if self.at(k) == ":" else k
        self.stop("block without its end")

    def statement(self, k):
        """the place after the statement that starts at k"""
        t = self.at(k)
        if t == "(" and self.at(k + 1) == "*":
            while k < len(self.t) and (self.t[k], self.at(k + 1)) != ("*", ")"): k += 1
            return self.statement(k + 2)
        if re.match(r"[A-Za-z_\\]", t) and self.at(k + 1) == ":" and self.at(k + 2) != ":": return self.statement(k + 2)
        if t == ";": return k + 1
        if t == "begin": return self.block(k, ("begin",), ("end",))
        if t == "fork": return self.block(k, ("fork",), ("join", "join_any", "join_none"))
        if t in WORDS: return self.statement(k + 1)
        if t in ("case", "casez", "casex"): return self.block(k, ("case", "casez", "casex"), ("endcase",))
        if t == "if":
            k = self.statement(self.closed(k + 1)); return self.statement(k + 1) if self.at(k) == "else" else k
        if t in ("for", "while", "repeat", "foreach", "wait"): return self.statement(self.closed(k + 1))
        if t == "forever": return self.statement(k + 1)
        if t == "do": return self.closed(self.statement(k + 1) + 1) + 1
        if t in ("assert", "assume", "cover", "@", "#", "-", "") or not re.match(r"[A-Za-z_\\{$+]", t): self.stop(f"`{t}` inside its branches")
        while self.at(k) != ";":
            k = self.closed(k) if self.at(k) in ("(", "[", "{") else k + 1
            if k >= len(self.t): self.stop("statement without its end")
        return k + 1


def explicit_check(text, token):
    pieces = [m.group(0) for m in token.finditer(text)]; code = [i for i, t in enumerate(pieces) if not t.isspace()]; r = Reader([pieces[i] for i in code])
    for k in range(len(code)):
        if r.t[k] not in ("unique", "unique0") or r.at(k + 1) != "if": continue
        conditions, j = [], k + 1
        while True:
            end = r.closed(j + 1); conditions.append(" ".join("".join(pieces[code[j + 1]:code[end - 1] + 1]).split())); j = r.statement(end)
            if r.at(j) != "else": break
            if r.at(j + 1) in WORDS or r.at(j + 1) == "begin" and r.at(j + 2) in ("if", *WORDS): r.stop("another `if` in its last branch")
            if r.at(j + 1) != "if": break
            j += 1
        pieces[code[k]] = "" if len(conditions) == 1 else "if (!$onehot0({" + ", ".join("|" + c for c in reversed(conditions)) + "})) ; else"
    return "".join(pieces)


def check_functions(text, compile_text):
    """A parameter computed by a function is worked out by the compiler, and there Verilator runs the first true branch like an `if`. circt-verilog
    refuses the function when two conditions are true, but only in the text as the customer wrote it. compile_text(text) returns its error, or \"\"."""
    if not re.search(r"\bfunction\b", text): return
    error = compile_text(text)
    if "in unique if statement" in error:
        line = re.search(r":(\d+):\d+: error: more than one match found in unique if", error)
        raise ValueError(f"unique if{' at line ' + line.group(1) if line else ''}: two conditions are true together in a function that computes a constant")
