#!/usr/bin/env python3
"""Genera un fsimage XML sintetico ma realistico per la NameNode (Hadoop 3.5.0).

Namespace: /data/teamTT/<tabella>/dt=2026-11-DD/<file>
  20 team x 100 tabelle x 20 date = 40.000 cartelle data, 100 file ciascuna = 4.000.000 file.
Nomi dei file (solo l'ultimo componente e' memorizzato nell'INode), tre famiglie:
  50% Spark:  part-NNNNN-<uuid del job>-c000.snappy.parquet  (uuid condiviso per cartella, come Spark reale)
  25% Hive/MR: 0000NN_0 oppure part-m-000NN
  25% log:    <app>-20261105-142233-<host>-<seq>.log.gz  (unici)
Blocchi: alterna 1 e 2 blocchi per file (media 1,5), replica 3. Id, genstamp e lunghezza
sono funzioni deterministiche dell'indice del blocco: NNDriver.java le ricalcola.
File caldi: le ultime 2 date su 20 (10%), elencati in hot_paths.txt.
"""
import os, random, sys, uuid

out_dir = sys.argv[1]
NFILES_PER_DIR = int(os.environ.get("FPD", "100"))
HOTD = int(os.environ.get("HOTD", "2"))  # ultime HOTD date = calde
TEAMS, TABLES, DATES = 20, 100, 20
BLOCK0 = 1073741825
BS = 134217728
rnd = random.Random(42)

def gs(i): return 1001 + i // 1000
def nbytes(i, last):  # i = indice globale del blocco
    return BS if not last else 1 + (i * 2654435761) % BS

APPS = ["ingest", "etl", "clicks", "orders", "billing", "search", "ads", "metrics"]
TABLE_WORDS = ["events", "sessions", "orders", "users", "payments", "impressions",
               "clicks", "inventory", "shipments", "logs", "features", "labels"]

inode_id = 16385  # root
dirs = []   # (id, name, parent_id, mtime, perm)
children = {16385: []}
names = {}
files_xml = open(os.path.join(out_dir, "files.part"), "w")
hot = open(os.path.join(out_dir, "hot_paths.txt"), "w")
bidx = 0
nfiles = 0
base_ms = 1793491200000  # 2026-11-01T00:00Z

def new_dir(name, parent, mtime, perm):
    global inode_id
    inode_id += 1
    dirs.append((inode_id, name, parent, mtime, perm))
    names[inode_id] = name.encode()
    children[parent].append(inode_id)
    children[inode_id] = []
    return inode_id

data = new_dir("data", 16385, base_ms, "hdfs:hadoop:0755")
for t in range(TEAMS):
    tname = "team%02d" % t
    owner = "svc_%s" % tname
    tid = new_dir(tname, data, base_ms, "%s:hadoop:0750" % owner)
    for tb in range(TABLES):
        tbl = "%s_%s_v%d" % (rnd.choice(APPS), rnd.choice(TABLE_WORDS), rnd.randint(1, 4))
        tbl = "%s_%03d" % (tbl, tb)
        tbid = new_dir(tbl, tid, base_ms, "%s:hadoop:0750" % owner)
        for d in range(DATES):
            day = d + 1
            dname = "dt=2026-11-%02d" % day
            dday_ms = base_ms + d * 86400000
            did = new_dir(dname, tbid, dday_ms + 3600000, "%s:hadoop:0750" % owner)
            job = str(uuid.UUID(int=rnd.getrandbits(128)))
            kind_split = rnd.random()
            for k in range(NFILES_PER_DIR):
                r = (k * 7 + day) % 4
                if r < 2:
                    fname = "part-%05d-%s-c000.snappy.parquet" % (k, job)
                elif r == 2:
                    fname = ("%06d_0" % k) if kind_split < 0.5 else ("part-m-%05d" % k)
                else:
                    sec = rnd.randint(0, 86399)
                    fname = "%s-202611%02d-%02d%02d%02d-host%04d-%d.log.gz" % (
                        rnd.choice(APPS), day, sec // 3600, (sec // 60) % 60, sec % 60,
                        rnd.randint(1, 4000), rnd.randint(1, 99999))
                inode_id += 1
                fid = inode_id
                children[did].append(fid)
                names[fid] = fname.encode()
                nb = 1 if (nfiles % 2 == 0) else 2
                mt = dday_ms + rnd.randint(3600000, 86000000)
                blocks = []
                for j in range(nb):
                    i = bidx
                    blocks.append("<block><id>%d</id><genstamp>%d</genstamp><numBytes>%d</numBytes></block>"
                                  % (BLOCK0 + i, gs(i), nbytes(i, j == nb - 1)))
                    bidx += 1
                files_xml.write(
                    "<inode><id>%d</id><type>FILE</type><name>%s</name><replication>3</replication>"
                    "<mtime>%d</mtime><atime>%d</atime><preferredBlockSize>%d</preferredBlockSize>"
                    "<permission>%s:hadoop:0640</permission><blocks>%s</blocks>\n</inode>\n"
                    % (fid, fname, mt, mt, BS, owner, "".join(blocks)))
                if d >= DATES - HOTD:
                    hot.write("/data/%s/%s/%s/%s\n" % (tname, tbl, dname, fname))
                nfiles += 1
files_xml.close(); hot.close()

nblocks = bidx
with open(os.path.join(out_dir, "fsimage.xml"), "w") as f:
    f.write('<?xml version="1.0"?>\n<fsimage><version><layoutVersion>-67</layoutVersion>'
            '<onDiskVersion>1</onDiskVersion><oivRevision>dbcc7cd797100e6b32cd84f85b53a5193a5f9af0</oivRevision></version>\n')
    f.write("<NameSection><namespaceId>2031275296</namespaceId><genstampV1>1000</genstampV1>"
            "<genstampV2>%d</genstampV2><genstampV1Limit>0</genstampV1Limit>"
            "<lastAllocatedBlockId>%d</lastAllocatedBlockId><txid>0</txid></NameSection>\n"
            % (gs(nblocks) + 1, BLOCK0 + nblocks))
    f.write("<ErasureCodingSection></ErasureCodingSection>\n")
    f.write("<INodeSection><lastInodeId>%d</lastInodeId><numInodes>%d</numInodes>"
            % (inode_id, 1 + len(dirs) + nfiles))
    f.write("<inode><id>16385</id><type>DIRECTORY</type><name></name><mtime>0</mtime>"
            "<permission>hdfs:supergroup:0755</permission><nsquota>9223372036854775807</nsquota>"
            "<dsquota>-1</dsquota></inode>\n")
    for (i, n, p, mt, perm) in dirs:
        f.write("<inode><id>%d</id><type>DIRECTORY</type><name>%s</name><mtime>%d</mtime>"
                "<permission>%s</permission><nsquota>-1</nsquota><dsquota>-1</dsquota></inode>\n"
                % (i, n, mt, perm))
    with open(os.path.join(out_dir, "files.part")) as fp:
        for line in fp:
            f.write(line)
    f.write("</INodeSection>\n<INodeReferenceSection></INodeReferenceSection>"
            "<SnapshotSection><snapshotCounter>0</snapshotCounter><numSnapshots>0</numSnapshots></SnapshotSection>\n"
            "<INodeDirectorySection>")
    for parent, ch in children.items():
        ch = sorted(ch, key=lambda c: names[c])  # la NameNode cerca i figli per nome con ricerca binaria
        if len(set(names[c] for c in ch)) != len(ch):
            raise SystemExit("nomi duplicati nella cartella %d" % parent)
        if ch:
            f.write("<directory><parent>%d</parent>%s</directory>\n"
                    % (parent, "".join("<child>%d</child>" % c for c in ch)))
    f.write("</INodeDirectorySection>\n<FileUnderConstructionSection></FileUnderConstructionSection>\n"
            "<SecretManagerSection><currentId>0</currentId><tokenSequenceNumber>0</tokenSequenceNumber>"
            "<numDelegationKeys>0</numDelegationKeys><numTokens>0</numTokens></SecretManagerSection>"
            "<CacheManagerSection><nextDirectiveId>1</nextDirectiveId><numDirectives>0</numDirectives>"
            "<numPools>0</numPools></CacheManagerSection>\n</fsimage>\n")
os.remove(os.path.join(out_dir, "files.part"))
print("dirs=%d files=%d blocks=%d lastInode=%d" % (len(dirs), nfiles, nblocks, inode_id))
