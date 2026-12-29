import sys,os,threading,time,traceback
sys.path.insert(0,os.environ["R"]+"/front"); import check
f,t=sys.argv[1].split(":"); t0=time.time(); main=threading.main_thread().ident
def w():
    while 1:
        time.sleep(4); fr=sys._current_frames()[main]; st=traceback.extract_stack(fr); print(f"{time.time()-t0:.0f}", " > ".join(f"{x.name}:{x.lineno}" for x in st if "/front/" in x.filename)[:260], flush=True)
threading.Thread(target=w,daemon=True).start()
print(round(time.time()-t0), str(check.judge([f],t))[:300], flush=True)
