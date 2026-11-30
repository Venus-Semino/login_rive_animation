"""Pruebas de Authentication Emulator. Solo localhost:9099; nunca Firebase real."""
import base64,json,time,urllib.request,urllib.error,uuid
origin='http://127.0.0.1:9099'
checks=[]
def post(action,data,expected=200):
    request=urllib.request.Request(origin+'/identitytoolkit.googleapis.com/v1/accounts:'+action+'?key=demo-key',data=json.dumps(data).encode(),headers={'Content-Type':'application/json'})
    try:
        with urllib.request.urlopen(request,timeout=10) as response: status=response.status;body=json.load(response)
    except urllib.error.HTTPError as error: status=error.code;body=json.load(error)
    assert status==expected,(action,status)
    return body
email='play-'+uuid.uuid4().hex+'@tecdesoftware.edu.mx';password='Temporal1!segura'
created=post('signUp',{'email':email,'password':password,'returnSecureToken':True});checks.append('registro')
post('signUp',{'email':email,'password':password,'returnSecureToken':True},400);checks.append('registro duplicado rechazado')
post('signInWithPassword',{'email':email,'password':'incorrecta','returnSecureToken':True},400);checks.append('credenciales incorrectas rechazadas')
login=post('signInWithPassword',{'email':email,'password':password,'returnSecureToken':True});assert login['localId']==created['localId'];checks.append('inicio de sesión')
post('sendOobCode',{'requestType':'PASSWORD_RESET','email':email});checks.append('recuperación')
post('delete',{'idToken':login['idToken']});checks.append('limpieza de usuario exclusivamente emulado')
def enc(value):return base64.urlsafe_b64encode(json.dumps(value).encode()).decode().rstrip('=')
now=int(time.time());token=enc({'alg':'none','typ':'JWT'})+'.'+enc({'iss':'https://accounts.google.com','aud':'demo-client','sub':'google-'+uuid.uuid4().hex,'email':'google-demo@correo.test','email_verified':True,'iat':now,'exp':now+3600})+'.'
google=post('signInWithIdp',{'requestUri':'http://localhost','postBody':'id_token='+token+'&providerId=google.com','returnSecureToken':True});assert google.get('idToken');checks.append('credencial Google emulada (no OAuth real)')
post('delete',{'idToken':google['idToken']})
print('PASS Authentication Emulator:',', '.join(checks))
