property audit : cs.AuditService

Class constructor()
	This.audit:=cs.AuditService.new()

Function createFromDecision($decisionID : Integer; $actorUserID : Integer) : Object
	var $decision : cs.PanelDecisionsEntity
	var $agreement : cs.GrantAgreementsEntity
	var $status : Object
	var $snapshot : Object
	var $version : cs.AgreementVersionsEntity

	$decision:=ds.PanelDecisions.get($decisionID)
	If (($decision=Null) | ($decision.decision#"approved"))
		return {success: False; message: "An approved panel decision is required"}
	End if
	If ($decision.application.grantAgreement#Null)
		return {success: True; agreementID: $decision.application.grantAgreement.ID; idempotent: True}
	End if

	ds.startTransaction()
	Try
		$agreement:=ds.GrantAgreements.new()
		$agreement.agreementCode:="AGR-"+String($decision.applicationID; "00000")
		$agreement.applicationID:=$decision.applicationID
		$agreement.status:="draft"
		$agreement.approvedAmount:=$decision.approvedAmount
		$agreement.startDate:=Current date+30
		$agreement.endDate:=Current date+395
		$agreement.currentVersion:=1
		$agreement.documentsComplete:=False
		$agreement.financeVerified:=False
		$status:=$agreement.save()
		If (Not($status.success))
			throw(1; "Agreement save failed")
		End if

		$snapshot:={agreementCode: $agreement.agreementCode; approvedAmount: $agreement.approvedAmount; conditions: $decision.conditions; startDate: $agreement.startDate; endDate: $agreement.endDate}
		$version:=This.saveVersion($agreement; "Initial agreement"; $snapshot; $actorUserID)
		If ($version=Null)
			throw(2; "Agreement version save failed")
		End if
		This.audit.record("GrantAgreements"; $agreement.ID; "agreement.created"; $actorUserID; "Agreement created from approved decision"; {}; $snapshot; Generate UUID)
		ds.validateTransaction()
	Catch
		ds.cancelTransaction()
		return {success: False; message: "Agreement creation was rolled back"}
	End try

	return {success: True; agreementID: $agreement.ID; versionID: $version.ID}

Function saveVersion($agreement : cs.GrantAgreementsEntity; $reason : Text; $snapshot : Object; $actorUserID : Integer) : cs.AgreementVersionsEntity
	var $version : cs.AgreementVersionsEntity
	var $status : Object

	$version:=ds.AgreementVersions.new()
	$version.agreementID:=$agreement.ID
	$version.versionNo:=$agreement.currentVersion
	$version.issuedAt:=Current date
	$version.issuedByUserID:=$actorUserID
	$version.changeReason:=$reason
	$version.snapshotJSON:=JSON Stringify($snapshot)
	$version.documentNumber:=$agreement.agreementCode+"-V"+String($agreement.currentVersion)
	$status:=$version.save()
	If (Not($status.success))
		return Null
	End if
	return $version

Function approveVariation($variationID : Integer; $actorUserID : Integer) : Object
	var $variation : cs.VariationsEntity
	var $agreement : cs.GrantAgreementsEntity
	var $snapshot : Object
	var $version : cs.AgreementVersionsEntity
	var $status : Object

	$variation:=ds.Variations.get($variationID)
	If (($variation=Null) | ($variation.status#"submitted"))
		return {success: False; message: "A submitted variation is required"}
	End if
	$agreement:=$variation.agreement

	ds.startTransaction()
	Try
		$agreement.currentVersion+=1
		$status:=$agreement.save()
		If (Not($status.success))
			throw(3; "Agreement version update failed")
		End if
		$snapshot:={agreementCode: $agreement.agreementCode; approvedAmount: $agreement.approvedAmount; variationCode: $variation.variationCode; variationReason: $variation.reason}
		$version:=This.saveVersion($agreement; $variation.reason; $snapshot; $actorUserID)
		If ($version=Null)
			throw(4; "Variation snapshot save failed")
		End if
		$variation.status:="approved"
		$variation.decidedAt:=Current date
		$variation.decidedByUserID:=$actorUserID
		$variation.newAgreementVersion:=$agreement.currentVersion
		$status:=$variation.save()
		If (Not($status.success))
			throw(5; "Variation save failed")
		End if
		This.audit.record("GrantAgreements"; $agreement.ID; "variation.approved"; $actorUserID; $variation.reason; {}; $snapshot; Generate UUID)
		ds.validateTransaction()
	Catch
		ds.cancelTransaction()
		return {success: False; message: "Variation transaction was rolled back"}
	End try

	return {success: True; agreementVersion: $agreement.currentVersion}

