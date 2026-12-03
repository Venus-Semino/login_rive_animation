from pathlib import Path
import os,subprocess,shutil,uuid,time
profile=Path('/tmp/lo-u3-basic-'+uuid.uuid4().hex[:8])
shutil.copytree('/tmp/lo-u3-basic',profile,ignore=shutil.ignore_patterns('.lock','lock'))
std=profile/'user/basic/Standard';std.mkdir(parents=True,exist_ok=True)
(profile/'user/basic/script.xlc').write_text('''<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE library:libraries PUBLIC "-//OpenOffice.org//DTD OfficeDocument 1.0//EN" "libraries.dtd"><library:libraries xmlns:library="http://openoffice.org/2000/library" xmlns:xlink="http://www.w3.org/1999/xlink"><library:library library:name="Standard" library:link="false"/></library:libraries>''')
(std/'script.xlb').write_text('''<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE library:library PUBLIC "-//OpenOffice.org//DTD OfficeDocument 1.0//EN" "library.dtd"><library:library xmlns:library="http://openoffice.org/2000/library" library:name="Standard" library:readonly="false" library:passwordprotected="false"><library:element library:name="Module1"/></library:library>''')
path=Path('entrega_u3/Portafolio_U3_Frontend_ENTREGA.docx').resolve()
code=f'''Sub Main
Dim args(0) as new com.sun.star.beans.PropertyValue
args(0).Name = "Hidden"
args(0).Value = True
doc = StarDesktop.loadComponentFromURL("{path.as_uri()}", "_blank", 0, args())
doc.refresh()
For k = 1 To 3
doc.TextFields.refresh()
For i = 0 To doc.DocumentIndexes.Count - 1
doc.DocumentIndexes.getByIndex(i).update()
Next i
Next k
Dim opts(1) as new com.sun.star.beans.PropertyValue
opts(0).Name = "FilterName"
opts(0).Value = "Office Open XML Text"
opts(1).Name = "Overwrite"
opts(1).Value = True
doc.storeAsURL("{path.as_uri()}", opts())
opts(0).Value = "writer_pdf_Export"
doc.storeToURL("{path.with_suffix('.pdf').as_uri()}", opts())
Open "/tmp/paginacion_u3.tsv" For Output As #1
Print #1, "PAGINAS" & Chr(9) & doc.CurrentController.PageCount
vc = doc.CurrentController.ViewCursor
e = doc.Text.createEnumeration()
Do While e.hasMoreElements()
p = e.nextElement()
If p.supportsService("com.sun.star.text.Paragraph") Then
If Left(p.ParaStyleName, 7) = "Heading" Or Left(p.String, 12) = "Captura real" Then
vc.gotoRange(p.Start, False)
Print #1, vc.Page & Chr(9) & Replace(p.String, Chr(10), " ")
End If
End If
Loop
Close #1
doc.close(True)
StarDesktop.terminate()
End Sub'''
import html
(std/'Module1.xba').write_text('<?xml version="1.0" encoding="UTF-8"?><!DOCTYPE script:module PUBLIC "-//OpenOffice.org//DTD OfficeDocument 1.0//EN" "module.dtd"><script:module xmlns:script="http://openoffice.org/2000/script" script:name="Module1" script:language="StarBasic">'+html.escape(code)+'</script:module>')
env=os.environ.copy();env['LD_LIBRARY_PATH']='/tmp/lo-runtime/usr/lib:/tmp/lo-runtime/usr/lib/libreoffice/program';env['SAL_USE_VCLPLUGIN']='svp'
Path('/tmp/paginacion_u3.tsv').unlink(missing_ok=True)
with open('/tmp/lo-basic.log','w') as log:
 r=subprocess.run(['/tmp/lo-runtime/usr/lib/libreoffice/program/soffice','-env:UserInstallation='+profile.as_uri(),'--headless','--norestore','macro:///Standard.Module1.Main'],env=env,stdout=log,stderr=log,timeout=60)
assert r.returncode==0 and Path('/tmp/paginacion_u3.tsv').exists(), 'Writer no produjo paginación actualizada'
print('exit',r.returncode,'paginacion',Path('/tmp/paginacion_u3.tsv').read_text().splitlines()[0])
