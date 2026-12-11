import statistics as st,re,os,sys
G="/tmp/claude-0/s/867835953231/scratchpad/g2/results/"
for c in sorted(os.listdir(G)):
    if not c.startswith("C") or not os.path.exists(G+c+"/rss.txt"): continue
    rows=[list(map(int,l.split())) for l in open(G+c+"/rss.txt") if len(l.split())==5]
    if not rows: continue
    gc=open(G+c+"/gc.log").read()
    d=[l for l in open(G+c+"/driver.txt") if l.startswith("t=")]
    pauses=[float(x) for x in re.findall(r"Pause \w+ \w* *([\d.]+)ms",gc)]
    print(c,len(rows),"rss",round(st.mean(r[1] for r in rows)/1024),"shm",round(st.mean(r[3] for r in rows)/1024),"anon",round(st.mean(r[2] for r in rows)/1024),"maj",len(re.findall("Major Collection",gc)),"min",len(re.findall("Minor Collection",gc)), d[-1].strip()[16:] if d else "")
