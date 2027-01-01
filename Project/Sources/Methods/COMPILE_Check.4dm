var $result : Object
var $file : 4D.File

$result:=Compile project({targets: ["arm64_macOS_lib"; "x86_64_generic"]})
Folder(fk logs folder).create()
$file:=Folder(fk logs folder).file("compile.json")
$file.setText(JSON Stringify($result; *))

LOG EVENT(Into system standard outputs; JSON Stringify($result); Information message)

If (Application info.headless)
	QUIT 4D
End if

