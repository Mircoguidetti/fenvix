import statistics as st,re,os,sys
G = (os.environ.get("RES") or os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "risultati")) + "/"
for c in sorted(os.listdir(G)):
    if not c.startswith("C") or not os.path.exists(G+c+"/rss.txt"): continue
    rows=[list(map(int,l.split())) for l in open(G+c+"/rss.txt") if len(l.split())==5]
    if not rows: continue
    gc=open(G+c+"/gc.log").read()
    d=[l for l in open(G+c+"/driver.txt") if l.startswith("t=")]
    pauses=[float(x) for x in re.findall(r"Pause \w+ \w* *([\d.]+)ms",gc)]
    print(c,len(rows),"rss",round(st.mean(r[1] for r in rows)/1024),"shm",round(st.mean(r[3] for r in rows)/1024),"anon",round(st.mean(r[2] for r in rows)/1024),"maj",len(re.findall("Major Collection",gc)),"min",len(re.findall("Minor Collection",gc)), d[-1].strip()[16:] if d else "")
