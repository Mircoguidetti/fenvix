"""Stesso conto di tetto_euro.py con i prezzi EC2 di EU (Frankfurt) dal listino ufficiale (prezzi_aws_ufficiali_14-12.txt);
gp3, S3, IPv4 e g6 con i prezzi di us-east-1 (limite basso). Serve a mostrare che il tetto vale solo in us-east-1."""
import re, runpy, io, contextlib
src = open(__file__.replace("tetto_francoforte.py", "tetto_euro.py")).read()
src = src.replace('"f2.12": 3.96, "sint": 0.8064, "f2.6": 1.98, "f2.48": 15.84, "r7i": 2.1168',
                  '"f2.12": 4.95, "sint": 0.966, "f2.6": 2.475, "f2.48": 19.80, "r7i": 2.5536')
assert '"f2.48": 19.80' in src
exec(compile(src, "tetto_euro_fra", "exec"))
