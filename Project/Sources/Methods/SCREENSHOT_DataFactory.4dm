//%attributes = {"invisible":true}
#DECLARE($formName : Text) : Object

var $data : Object

If ($formName="GrantPath")
	$data:=cs.GrantPathForm.new()
	$data.showSection("dashboard")
	return $data
End if
return {}
