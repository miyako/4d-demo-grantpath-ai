var $result : Object

$result:=cs.DocumentService.new().printAgreement(ds.GrantAgreements.all().first().ID)
LOG EVENT(Into system standard outputs; JSON Stringify($result); Information message)
If (Application info.headless)
	QUIT 4D
End if

