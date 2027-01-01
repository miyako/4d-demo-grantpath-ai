var $result : Object

If (FORM Event.code=On Clicked)
	Case of
		: (Form.section="agreements")
			$result:=DOC_PrintAgreement(Form.selected.ID)
		: (Form.section="payments")
			$result:=DOC_PrintPayment(Form.selected.ID)
		Else
			If (Form.selected.panelDecision#Null)
				$result:=DOC_PrintDecision(Form.selected.panelDecision.ID)
			End if
	End case
	If (($result#Null) & ($result.success))
		ALERT("PDF created at:\n"+$result.path)
	End if
End if
