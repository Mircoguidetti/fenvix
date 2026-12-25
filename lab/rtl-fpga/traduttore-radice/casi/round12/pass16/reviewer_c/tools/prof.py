import sys,faulthandler; faulthandler.dump_traceback_later(20,exit=True)
sys.argv=sys.argv[1:]; exec(open(sys.argv[0]).read())
