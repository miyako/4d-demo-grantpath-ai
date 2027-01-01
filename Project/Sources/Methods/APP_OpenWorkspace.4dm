//%attributes = {"invisible":true}
#DECLARE($section : Text)

var $window : Integer
var $data : Object

$data:=cs.GrantPathForm.new()
$data.showSection($section)
$window:=Open form window("GrantPath"; Plain form window)
SET WINDOW RECT(48; 52; 1458; 890)
DIALOG("GrantPath"; $data; *)

