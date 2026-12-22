from http.server import HTTPServer, BaseHTTPRequestHandler
import json
import socket

class Handler(BaseHTTPRequestHandler):

    def do_GET(self):
        if self.path != "/health":
            self.send_error(404)
            return

        data = json.dumps({
            "status": "healthy",
            "service": "enterprise-app",
            "hostname": socket.gethostname()
        }).encode()

        self.send_response(200)
        self.send_header("Content-Type", "application/json")
        self.send_header("Content-Length", str(len(data)))
        self.end_headers()
        self.wfile.write(data)

print("Enterprise application starting", flush=True)
HTTPServer(("127.0.0.1", 8080), Handler).serve_forever()
