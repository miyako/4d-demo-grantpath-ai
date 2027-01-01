//%attributes = {"invisible":true}
var $screenshotPath : Text
$screenshotPath:=Form.__screenshotPath

If ($screenshotPath#"")
	var $screenshot : Picture
	FORM SCREENSHOT($screenshot)

	var $file : 4D.File
	$file:=File($screenshotPath)
	$file.parent.create()
	WRITE PICTURE FILE($file.platformPath; $screenshot)
End if

ACCEPT
QUIT 4D

