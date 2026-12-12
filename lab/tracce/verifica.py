import sys,os,json,pyarrow.parquet as pq
root=sys.argv[1]; t=json.load(open(sys.argv[2]))
exp={f['path'][5:]:f.get('lfs',{}).get('size',f['size']) for f in t if f['type']=='file' and f['path'].split('/')[1] in('openhands','sweagent')}
rows={'openhands':0,'sweagent':0}; byt={'openhands':0,'sweagent':0}; bad=[]
cols=None
for rel,sz in exp.items():
    p=os.path.join(root,rel)
    if not os.path.exists(p) or os.path.getsize(p)!=sz: bad.append(rel); continue
    m=pq.ParquetFile(p); rows[rel.split('/')[0]]+=m.metadata.num_rows; byt[rel.split('/')[0]]+=sz
    cols=cols or m.schema_arrow.names
print('file attesi',len(exp),'mancanti/errati',len(bad),bad[:5])
for k in rows: print(k,'righe',rows[k],'GiB',round(byt[k]/2**30,2))
print('colonne',cols)
sys.exit(1 if bad else 0)
