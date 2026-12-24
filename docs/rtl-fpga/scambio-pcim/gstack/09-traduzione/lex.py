"""Splits C, C++, SystemVerilog and Python sources into (kind, text) pieces: comment, text, name, other, space. Joining them gives the file back."""
import io, re, tokenize, token as T
SV = re.compile(r"""(?P<comment>//[^\n]*|/\*.*?\*/)|(?P<text>"(?:\\.|[^"\\\n])*")|(?P<other>(?:\d[\d_]*)?'[sS]?[bodhBODH][0-9a-fA-F_xzXZ?]+|'[01xz](?![\w])|\d[\w.]*)|(?P<name>[A-Za-z_$][\w$]*)|(?P<space>\s+)|(?P<punct>.)""", re.S)
CC = re.compile(r"""(?P<comment>//[^\n]*|/\*.*?\*/)|(?P<include><[\w./]+>(?=\s*\n))|(?P<text>"(?:\\.|[^"\\\n])*"|'(?:\\.|[^'\\\n])')|(?P<other>\.?\d[\w.]*(?:[eE][+-]\d+)?)|(?P<name>[A-Za-z_]\w*)|(?P<space>\s+)|(?P<punct>.)""", re.S)

def c(text, sv=False):
    out = []
    for m in (SV if sv else CC).finditer(text):
        k = m.lastgroup
        out.append(('other' if k in ('punct', 'include') else k, m[0]))
    assert ''.join(t for _k, t in out) == text
    return out

def py(text):
    lines = text.splitlines(keepends=True)
    starts = [0]
    for l in lines: starts.append(starts[-1] + len(l))
    at = lambda p: starts[p[0] - 1] + p[1]
    out, pos = [], 0
    kinds = {T.COMMENT: 'comment', T.STRING: 'text', T.NAME: 'name', T.FSTRING_MIDDLE: 'fmid'}
    for t in tokenize.generate_tokens(io.StringIO(text).readline):
        a, b = at(t.start), at(t.end)
        if t.type in (T.NEWLINE, T.NL, T.INDENT, T.DEDENT, T.ENDMARKER): continue
        if t.type == T.FSTRING_MIDDLE:      # braces doubled in the source: take the source up to the next token
            pass
        if a > pos: out.append(('space', text[pos:a]))
        if b > a: out.append((kinds.get(t.type, 'other'), text[a:b]))
        pos = max(pos, b)
    if pos < len(text): out.append(('space', text[pos:]))
    assert ''.join(t for _k, t in out) == text, 'python pieces do not join'
    return out
def lex(path, text):
    if path.endswith('.py'): return py(text)
    return c(text, path.endswith(('.sv', '.svh', '.v')))
