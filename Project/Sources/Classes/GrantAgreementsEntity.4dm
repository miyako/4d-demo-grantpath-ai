Class extends Entity

Alias organisationName application.organisation.legalName
Alias projectTitle application.title

Function get paidAmount() : Real
	return This.payments.query("status = :1"; "released").sum("amount")

Function get remainingAmount() : Real
	return This.approvedAmount-This.paidAmount

Function event validateSave($event : Object) : Object
	If (This.approvedAmount<0)
		return {errCode: 1; message: "Approved amount cannot be negative"; seriousError: False}
	End if
	return {errCode: 0}
