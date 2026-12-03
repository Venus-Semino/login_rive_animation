const fs=require('fs');
const auth=require('/home/venus/.npm-global/lib/node_modules/firebase-tools/lib/auth');
(async()=>{
 const account=auth.getGlobalDefaultAccount();
 if(!account){console.log('Sin sesión Firebase CLI');process.exitCode=1;return;}
 const tokens=await auth.getAccessToken(account.tokens.refresh_token,['https://www.googleapis.com/auth/cloud-platform','https://www.googleapis.com/auth/firebase']);
 const base='https://identitytoolkit.googleapis.com/admin/v2/projects/flutter-spring-venus/defaultSupportedIdpConfigs/google.com';
 const res=await fetch(base,{headers:{Authorization:'Bearer '+tokens.access_token}});
 const config=await res.json();
 const local=JSON.parse(fs.readFileSync('android/app/google-services.json','utf8'));
 const web=local.client[0].oauth_client.find(x=>x.client_type===3);
 const summary={http:res.status,enabled:config.enabled===true,web_client_matches:!!web&&web.client_id===config.clientId,nota:'Consulta autenticada de solo lectura; no se guardaron secretos ni tokens; no se modificó configuración externa.'};
 if(!res.ok)summary.error=config.error?.status;
 fs.writeFileSync('entrega_u3/registros/firebase_google_console_cierre.json',JSON.stringify(summary,null,2));
 console.log(JSON.stringify(summary));
})().catch(()=>{console.log('No se pudo consultar configuración Firebase; se omiten detalles que puedan incluir credenciales.');process.exitCode=1});
