import os,sys,time,subprocess,json
from pathlib import Path
runtime='/tmp/lo-runtime/usr'
os.environ['LD_LIBRARY_PATH']=runtime+'/lib:'+runtime+'/lib/libreoffice/program'
os.environ['SAL_USE_VCLPLUGIN']='svp'
os.environ['LANGTAG_DATA']=runtime+'/share/liblangtag'
sys.path[:0]=[runtime+'/lib/python3.14/site-packages',runtime+'/lib/libreoffice/program']
log=open('/tmp/lo-u3.log','w')
proc=subprocess.Popen([runtime+'/lib/libreoffice/program/soffice','-env:UserInstallation=file:///tmp/lo-u3-render-profile3','--headless','--accept=socket,host=127.0.0.1,port=2011;urp;StarOffice.ComponentContext','--norestore','--nodefault','--nofirststartwizard'],stdout=log,stderr=log)
try:
 import uno
 from com.sun.star.beans import PropertyValue
 def prop(n,v):
  p=PropertyValue();p.Name=n;p.Value=v;return p
 local=uno.getComponentContext();resolver=local.ServiceManager.createInstanceWithContext('com.sun.star.bridge.UnoUrlResolver',local)
 for _ in range(40):
  try:ctx=resolver.resolve('uno:socket,host=127.0.0.1,port=2011;urp;StarOffice.ComponentContext');break
  except Exception:time.sleep(.25)
 else:raise RuntimeError('LibreOffice no inició, ver /tmp/lo-u3.log')
 desktop=ctx.ServiceManager.createInstanceWithContext('com.sun.star.frame.Desktop',ctx)
 path=Path(sys.argv[1]).resolve();doc=desktop.loadComponentFromURL(path.as_uri(),'_blank',0,(prop('Hidden',True),))
 doc.refresh()
 for _ in range(3):
  doc.TextFields.refresh()
  for i in range(doc.DocumentIndexes.Count):doc.DocumentIndexes.getByIndex(i).update()
 doc.storeAsURL(path.as_uri(),(prop('FilterName','Office Open XML Text'),prop('Overwrite',True)))
 doc.storeToURL(path.with_suffix('.pdf').as_uri(),(prop('FilterName','writer_pdf_Export'),prop('Overwrite',True)))
 # Real page mapping using Writer layout, excluding index paragraphs.
 vc=doc.CurrentController.ViewCursor;pages={}
 enum=doc.Text.createEnumeration()
 while enum.hasMoreElements():
  p=enum.nextElement()
  if p.supportsService('com.sun.star.text.Paragraph'):
   txt=p.String.strip()
   if txt and (p.ParaStyleName.startswith('Heading') or txt.startswith('Captura real del Samsung')):
    vc.gotoRange(p.Start,False);pages[txt]=vc.Page
 Path('entrega_u3/registros/paginacion_cierre.json').write_text(json.dumps({'paginas':doc.CurrentController.PageCount,'ubicaciones':pages},indent=2,ensure_ascii=False))
 print('paginas',doc.CurrentController.PageCount,'ubicaciones',len(pages))
 doc.close(True);desktop.terminate()
finally:
 proc.terminate()
