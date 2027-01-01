property audit : cs.AuditService

Class constructor()
	This.audit:=cs.AuditService.new()

Function gate($payment : cs.PaymentsEntity) : Object
	var $reasons : Collection:=[]
	var $agreement : cs.GrantAgreementsEntity
	var $milestone : cs.MilestonesEntity

	If ($payment=Null)
		return {allowed: False; reasons: ["Payment not found"]}
	End if

	$agreement:=$payment.agreement
	$milestone:=$payment.milestone

	If (Not($agreement.documentsComplete))
		$reasons.push("Agreement documents are incomplete")
	End if
	If (Not($agreement.financeVerified))
		$reasons.push("Finance verification is incomplete")
	End if
	If (($milestone.requiresProgramApproval) & (Not($milestone.programApproved)))
		$reasons.push("Programme approval is missing")
	End if
	If (($milestone.requiresFinanceApproval) & (Not($milestone.financeApproved)))
		$reasons.push("Finance approval is missing")
	End if
	If ($milestone.evidence.query("reviewStatus = :1"; "approved").length=0)
		$reasons.push("Approved milestone evidence is missing")
	End if
	If (($payment.programApprovedByUserID#Null) & ($payment.financeApprovedByUserID=$payment.programApprovedByUserID))
		$reasons.push("Programme and finance approvals must be segregated")
	End if

	return {allowed: ($reasons.length=0); reasons: $reasons}

Function release($paymentID : Integer; $financeUserID : Integer; $reason : Text) : Object
	var $payment : cs.PaymentsEntity
	var $gate : Object
	var $status : Object

	$payment:=ds.Payments.get($paymentID)
	If ($payment=Null)
		return {success: False; message: "Payment not found"}
	End if
	If ($payment.status="released")
		return {success: True; paymentID: $payment.ID; idempotent: True}
	End if

	$payment.financeApprovedByUserID:=$financeUserID
	$gate:=This.gate($payment)
	If (Not($gate.allowed))
		$payment.status:="blocked"
		$payment.blockReason:=$gate.reasons.join("; ")
		$payment.save()
		return {success: False; message: $payment.blockReason; reasons: $gate.reasons}
	End if

	ds.startTransaction()
	Try
		$payment.status:="released"
		$payment.blockReason:=""
		$payment.releasedAt:=Current date
		$status:=$payment.save()
		If (Not($status.success))
			throw(1; "Payment save failed")
		End if
		This.audit.record("Payments"; $payment.ID; "payment.released"; $financeUserID; $reason; {}; {amount: $payment.amount; paymentCode: $payment.paymentCode}; Generate UUID)
		ds.validateTransaction()
	Catch
		ds.cancelTransaction()
		return {success: False; message: "Payment release was rolled back"}
	End try

	return {success: True; paymentID: $payment.ID}

