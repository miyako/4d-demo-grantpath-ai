//%attributes = {}

var $seed : Object
var $window : Integer
var $data : Object

$seed:=cs.SeedService.new().ensure()
If (Not($seed.success))
	ALERT("GrantPath could not initialise its demonstration data: "+$seed.message)
	return
End if

$data:=cs.GrantPathForm.new()
$data.showSection("dashboard")
$window:=Open form window("GrantPath"; Plain form window)
SET WINDOW RECT(48; 52; 1458; 890)
DIALOG("GrantPath"; $data; *)

