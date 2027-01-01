var $result : Object

$result:=cs.DocumentService.new().exportAudit()
If ($result.success)
	ALERT("Audit export created at:\n"+$result.path)
Else
	ALERT("Audit export failed:\n"+$result.message)
End if

