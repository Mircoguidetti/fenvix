# Conta, nelle tracce OpenHands, i comandi che lasciano processi accesi durante le attese del modello.
# Uso: python3 -I classifica_tracce.py <file.parquet> [...]
import sys, json, re, collections
import pyarrow.parquet as pq
PAT = {
  'sfondo (& / nohup / setsid)': re.compile(r'(nohup |setsid |&\s*$|&\s*;|&\s*\n|& disown)', re.M),
  'gradle (demone)': re.compile(r'\bgradlew?\b'),
  'maven': re.compile(r'\bmvn\b'),
  'language server': re.compile(r'\b(pyright-langserver|pylsp|gopls|typescript-language-server|tsserver|rust-analyzer|jdtls|clangd)\b'),
  'dev server (vite/next/npm run dev/webpack serve)': re.compile(r'\b(vite(?! build)|next dev|npm run dev|yarn dev|pnpm dev|webpack serve|webpack-dev-server)\b'),
  'watch (--watch / -w)': re.compile(r'(--watch\b|\bwatch\b)'),
  'jupyter/ipython': re.compile(r'\b(jupyter|ipython)\b'),
}
tot = 0; per_lang = collections.Counter(); hit = collections.Counter(); hit_lang = collections.Counter(); calls = 0; tools = collections.Counter()
for f in sys.argv[1:]:
    t = pq.read_table(f, columns=['language', 'messages'])
    for lang, msgs in zip(t.column('language').to_pylist(), t.column('messages').to_pylist()):
        tot += 1; per_lang[lang] += 1
        cmds = []
        for m in msgs or []:
            for tc in (m.get('tool_calls') or []):
                calls += 1; tools[tc['function']['name']] += 1
                if tc['function']['name'] == 'execute_bash':
                    try: cmds.append(json.loads(tc['function']['arguments']).get('command', ''))
                    except Exception: cmds.append(tc['function']['arguments'])
        txt = '\n'.join(c for c in cmds if isinstance(c, str))
        for k, p in PAT.items():
            if p.search(txt): hit[k] += 1; hit_lang[(k, lang)] += 1
print(f"traiettorie {tot}, chiamate a tool {calls}")
print("tool:", tools.most_common(8))
print("lingue:", per_lang.most_common(8))
for k in PAT:
    print(f"{k}: {hit[k]} traiettorie ({100*hit[k]/tot:.2f}%)")
print("gradle per lingua:", [(l, n) for (k, l), n in hit_lang.items() if k.startswith('gradle')])
