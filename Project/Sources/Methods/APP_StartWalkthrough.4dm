var $window : Integer
var $data : Object

$data:=cs.WalkthroughService.new().scenario()
$window:=Open form window("Walkthrough"; Movable form dialog box)
DIALOG("Walkthrough"; $data)
CLOSE WINDOW($window)

