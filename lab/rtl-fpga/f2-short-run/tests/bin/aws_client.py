"""Hands one command to `fake_aws.py --serve`: arguments, environment, and the three open files. If the page is killed, so is this."""
import json
import os
import socket
import sys

s = socket.socket(socket.AF_UNIX)
s.connect(os.environ["FAKE_SERVER"])
text = json.dumps([sys.argv[1:], {**os.environ, "FAKE_GROUP": str(os.getpgid(0))}, os.getcwd()]).encode()
socket.send_fds(s, [len(text).to_bytes(8, "big")], [0, 1, 2])
s.sendall(text)
answer = s.recv(1)
sys.exit(answer[0] if answer else 255)
