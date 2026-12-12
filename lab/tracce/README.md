# Tracce registrate per la prova 1

Dataset pubblico `nvidia/Open-SWE-Traces` (Hugging Face, licenza CC BY 4.0). Scaricati solo gli split
`openhands` e `sweagent` il 12 dicembre 2026. Le tracce NON sono nel repo (30,5 GiB).

**Cosa contengono** [misurato, `verifica.py`]: 240 file parquet; openhands 282.631 traiettorie (14,71 GiB),
sweagent 281.206 (15,80 GiB). Colonne: instance_id, repo, license, language, trajectory_id, messages
(ruolo, testo, ragionamento, tool chiamati), tools, resolved, metadata, hf_dataset_name.

Versione scaricata: revisione `ff9795fd83e47a856aacbbe8c3775ba5ec3100c8` (ultima modifica 8 dicembre 2026).

**Cosa NON contengono** [misurato, schema dei parquet]: nessun campo con tempi o date. Mancano i tempi di attesa del modello e la
durata dei tool. Nel testo restituito dai tool compaiono a volte tempi sparsi (es. "217 passed in 0.17s" di pytest):
non sono una misura sistematica delle attese. Danno la sequenza dei tool chiamati, non quanto dura ogni attesa: i tempi vanno presi da un'altra
fonte o stimati (da dichiarare come stima).

## Come rifarlo
1. `curl -s "https://huggingface.co/api/datasets/nvidia/Open-SWE-Traces/tree/ff9795fd83e47a856aacbbe8c3775ba5ec3100c8/data?recursive=true" > /tmp/tree.json`
2. `python3 -I scarica.py <cartella>` (6 download in parallelo, controlla la dimensione di ogni file)
3. Verifica in due modi (serve un python con pyarrow, es. `python3 -m venv /tmp/venv && /tmp/venv/bin/pip install pyarrow`):
   - `/tmp/venv/bin/python -I verifica.py <cartella> /tmp/tree.json` (dimensioni, righe, schema);
   - hash: `python3 -I -c "import json;[print(f['lfs']['oid']+'  '+f['path'][5:]) for f in json.load(open('/tmp/tree.json')) if f['type']=='file' and f['path'].split('/')[1] in('openhands','sweagent')]" > /tmp/sha.txt`
     poi `cd <cartella> && sha256sum -c --quiet /tmp/sha.txt` (tutti e 240 corretti il 12 dicembre).

## Dove stanno (aggiornato 12 dicembre 2026, sera)
La cartella condivisa del progetto si è riempita a 12,0 GiB ("No space left on device"; non ho verificato se è un limite fisso).
In `/mnt/project-files/agenti/tracce/` restano **104 file su 240**, tutti con sha256 controllato (`sha256_240.txt`).
Gli altri 136 si scaricano sul disco della sessione quando servono: 173 file hanno richiesto meno di 10 minuti.
- Tracce: `python3 -I scarica.py <cartella_locale> /tmp/tree.json`, poi `cd <cartella_locale> && sha256sum -c <repo>/lab/tracce/sha256_240.txt` (percorso completo del file nel repo; con `--ignore-missing` controlla solo i file presenti, per esempio i 104 nella cartella condivisa).
- Metadati SWE-rebench-V2 (32.079 compiti, colonna `image_name` con l'immagine Docker di ogni compito, revisione d7608f0):
  `./metadati.sh <cartella_locale>` (409 MiB, controlla lo sha256).

Nota: copiare 6 file grandi insieme sulla cartella condivisa del progetto l'ha fatta staccare. Copiare un file alla volta.
