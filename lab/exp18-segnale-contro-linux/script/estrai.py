"""Estrae dalle tracce OpenHands (parquet, dataset deepseek_v4_flash_0731/swe-rebench-v2) le traiettorie scelte.
Per ogni passo: caratteri prodotti dal modello (ragionamento, testo, argomenti dei tool) e le chiamate ai tool.
Uso: python estrai.py PARQUET_DIR REBENCH_PARQUET USCITA.json instance_id:trajectory_id ...
Nessun tempo e nessun calcolo qui: solo copia dei campi. I tempi si calcolano in tempi.py."""
import json, sys, glob
import pyarrow.parquet as pq

def main():
    pdir, reb, out, *voluti = sys.argv[1:]
    voluti = dict(v.split(':') for v in voluti)
    img = {r['instance_id']: r for r in pq.read_table(reb, columns=['instance_id', 'image_name', 'base_commit']).to_pylist()}
    trovate = {}
    for path in sorted(glob.glob(pdir + '/*.parquet')):
        f = pq.ParquetFile(path)
        for g in range(f.metadata.num_row_groups):
            t = f.read_row_group(g, columns=['instance_id', 'trajectory_id', 'language', 'messages', 'resolved'])
            for r in t.to_pylist():
                if voluti.get(r['instance_id']) != r['trajectory_id']:
                    continue
                passi = []
                for m in r['messages']:
                    if m['role'] == 'user' and not passi:
                        primo_utente = m['content']
                    if m['role'] != 'assistant':
                        continue
                    tcs = m['tool_calls'] or []
                    passi.append({
                        'car_ragionamento': len(m['reasoning_content'] or ''),
                        'car_testo': len(m['content'] or ''),
                        'car_argomenti': sum(len(tc['function']['arguments'] or '') for tc in tcs),
                        'tool': [{'nome': tc['function']['name'], 'argomenti': json.loads(tc['function']['arguments'] or '{}')} for tc in tcs],
                    })
                ws = primo_utente.split('<uploaded_files>')[1].split('</uploaded_files>')[0].strip()
                trovate[r['instance_id']] = {'instance_id': r['instance_id'], 'trajectory_id': r['trajectory_id'],
                                             'linguaggio': r['language'], 'risolta': r['resolved'],
                                             'immagine': img[r['instance_id']]['image_name'], 'cartella_traccia': ws,
                                             'file_parquet': path.split('/')[-1], 'passi': passi}
        if len(trovate) == len(voluti):
            break
    json.dump(list(trovate.values()), open(out, 'w'), indent=1)
    print(len(trovate), 'traiettorie scritte in', out)

main()
