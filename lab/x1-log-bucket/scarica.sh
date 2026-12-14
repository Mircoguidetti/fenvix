#!/usr/bin/env bash
# Scarica 3 dataset di log reali (Loghub, Zenodo record 8196385) in una cartella dati separata.
# Totale circa 67 MB compressi. Uso: bash scarica.sh <cartella_dati>
set -euo pipefail
D="${1:?cartella dati}"
mkdir -p "$D"
cd "$D"
for f in SSH.tar.gz OpenStack.tar.gz BGL.zip; do
  [ -s "$f" ] || curl -sSL --max-time 600 -o "$f" "https://zenodo.org/records/8196385/files/$f?download=1"
done
mkdir -p ssh openstack bgl
tar -xzf SSH.tar.gz -C ssh
tar -xzf OpenStack.tar.gz -C openstack
python3 -I -c "import zipfile,sys; zipfile.ZipFile(sys.argv[1]).extractall(sys.argv[2])" BGL.zip bgl
find . -type f -name '*.log' -exec ls -l {} \;
