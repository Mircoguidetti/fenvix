"""Modello finto fuori dalla sandbox: /stream?w=W manda un pezzo ogni 0,5 s per W secondi (risposta in streaming)."""
import http.server, socketserver, time, urllib.parse
class H(http.server.BaseHTTPRequestHandler):
    def log_message(self, *a): pass
    def do_GET(self):
        w = float(urllib.parse.parse_qs(urllib.parse.urlparse(self.path).query).get("w", ["12"])[0])
        self.send_response(200); self.send_header("Content-Type", "text/plain"); self.end_headers()
        t0 = time.time(); i = 0
        while time.time() - t0 < w:
            self.wfile.write(f"pezzo {i}\n".encode()); self.wfile.flush(); i += 1
            time.sleep(0.5)
class S(socketserver.ThreadingMixIn, http.server.HTTPServer): daemon_threads = True
S(("127.0.0.1", 8098), H).serve_forever()
