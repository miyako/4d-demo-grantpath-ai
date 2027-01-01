var $result : Object

If (FORM Event.code=On Clicked)
	$result:=cs.PreferencesService.new().save(Form)
	If ($result.success)
		ACCEPT
	Else
		ALERT("Preferences could not be saved.")
	End if
End if

