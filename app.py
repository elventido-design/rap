from flask import Flask, render_template
import socket
app=Flask(__name__)
@app.get('/')
def index(): return render_template('index.html')
@app.get('/api/health')
def health(): return {'ok':True,'mode':'local','external_connections':False}
def local_ip():
    s=socket.socket(socket.AF_INET,socket.SOCK_DGRAM)
    try: s.connect(('127.0.0.1',1)); return s.getsockname()[0]
    except: return '127.0.0.1'
    finally: s.close()
if __name__=='__main__':
    print('='*55); print(' MIRA TU VIDA 22 — V5 LOCAL'); print(' http://localhost:5000'); print(' MODO: contenido local / sin APIs / sin streams'); print('='*55)
    app.run(host='127.0.0.1',port=5000,debug=False)
