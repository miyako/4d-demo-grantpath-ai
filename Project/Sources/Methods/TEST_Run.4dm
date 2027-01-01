var $runner : cs.AcceptanceTests
var $result : Object
var $file : 4D.File

$runner:=cs.AcceptanceTests.new()
Try
	$result:=$runner.runAll()
Catch
	$result:={success: False; fatal: True; stage: $runner.stage; errors: Last errors}
End try
Folder(fk logs folder).create()
$file:=Folder(fk logs folder).file("acceptance.json")
$file.setText(JSON Stringify($result; *))

If ($result.success)
	LOG EVENT(Into system standard outputs; "GRANTPATH_ACCEPTANCE_OK"; Information message)
Else
	LOG EVENT(Into system standard outputs; "GRANTPATH_ACCEPTANCE_FAILED"; Error message)
End if

If (Application info.headless)
	QUIT 4D
End if

