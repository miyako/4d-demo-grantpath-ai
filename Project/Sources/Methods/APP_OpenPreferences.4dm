var $window : Integer
var $data : Object

$data:=cs.PreferencesService.new().load("demo.program")
$window:=Open form window("Preferences"; Movable form dialog box)
DIALOG("Preferences"; $data)
CLOSE WINDOW($window)

