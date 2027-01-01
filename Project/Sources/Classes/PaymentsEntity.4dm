Class extends Entity

Function get releasable() : Boolean
	return cs.PaymentService.new().gate(This).allowed

Function event validateSave($event : Object) : Object
	If (This.amount<0)
		return {errCode: 1; message: "Payment amount cannot be negative"; seriousError: False}
	End if
	If ((This.programApprovedByUserID#Null) & (This.programApprovedByUserID=This.financeApprovedByUserID))
		return {errCode: 2; message: "Approval segregation is required"; seriousError: False}
	End if
	return {errCode: 0}

