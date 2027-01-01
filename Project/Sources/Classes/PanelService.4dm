property audit : cs.AuditService

Class constructor()
	This.audit:=cs.AuditService.new()

Function committedAmount($fundingRoundID : Integer) : Real
	return ds.PanelDecisions.query("application.fundingRoundID = :1 and decision = :2"; $fundingRoundID; "approved").sum("approvedAmount")

Function decide($applicationID : Integer; $rankPosition : Integer; $decisionKey : Text; $approvedAmount : Real; $conditions : Text; $departureReason : Text; $actorUserID : Integer) : Object
	var $application : cs.ApplicationsEntity
	var $round : cs.FundingRoundsEntity
	var $existing : cs.PanelDecisionsEntity
	var $decision : cs.PanelDecisionsEntity
	var $committed : Real
	var $status : Object

	$application:=ds.Applications.get($applicationID)
	If ($application=Null)
		return {success: False; message: "Application not found"}
	End if
	If ($application.eligibilityStatus#"eligible")
		return {success: False; message: "Ineligible applications cannot be approved"}
	End if
	If (($decisionKey="approved") & ($approvedAmount<=0))
		return {success: False; message: "An approved award needs a positive amount"}
	End if
	If (($departureReason="") & ($rankPosition>1) & ($decisionKey="approved"))
		return {success: False; message: "A departure from ranking requires a reason"}
	End if

	$round:=$application.fundingRound
	$existing:=ds.PanelDecisions.query("applicationID = :1"; $applicationID).first()
	$committed:=This.committedAmount($round.ID)
	If ($existing#Null)
		$committed-=$existing.approvedAmount
	End if
	If (($decisionKey="approved") & (($committed+$approvedAmount)>$round.availableBudget))
		return {success: False; message: "The decision would exceed the funding round budget"}
	End if

	ds.startTransaction()
	Try
		If ($existing=Null)
			$decision:=ds.PanelDecisions.new()
			$decision.applicationID:=$applicationID
			$decision.versionNo:=1
		Else
			$decision:=$existing
			$decision.versionNo+=1
		End if
		$decision.rankPosition:=$rankPosition
		$decision.decision:=$decisionKey
		$decision.approvedAmount:=$approvedAmount
		$decision.conditions:=$conditions
		$decision.departureReason:=$departureReason
		$decision.decidedByUserID:=$actorUserID
		$decision.decidedAt:=Current date
		$status:=$decision.save()
		If (Not($status.success))
			throw(1; "Decision save failed")
		End if
		$application.status:=Choose($decisionKey="approved"; "awarded"; "declined")
		$status:=$application.save()
		If (Not($status.success))
			throw(2; "Application state save failed")
		End if
		This.audit.record("Applications"; $application.ID; "panel."+$decisionKey; $actorUserID; Choose($departureReason#""; $departureReason; "Panel decision recorded"); {}; {approvedAmount: $approvedAmount; rank: $rankPosition}; Generate UUID)
		ds.validateTransaction()
	Catch
		ds.cancelTransaction()
		return {success: False; message: "Panel decision transaction was rolled back"}
	End try

	return {success: True; decisionID: $decision.ID; committed: $committed+$approvedAmount}

