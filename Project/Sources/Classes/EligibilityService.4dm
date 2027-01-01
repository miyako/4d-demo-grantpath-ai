property audit : cs.AuditService

Class constructor()
	This.audit:=cs.AuditService.new()

Function evaluate($application : cs.ApplicationsEntity; $actorUserID : Integer) : Object
	var $results : Collection:=[]
	var $rule : Object
	var $round : cs.FundingRoundsEntity
	var $organisation : cs.OrganisationsEntity
	var $passed : Boolean:=True
	var $check : cs.EligibilityChecksEntity
	var $status : Object
	var $existing : cs.EligibilityChecksSelection

	If ($application=Null)
		return {success: False; message: "Application not found"}
	End if

	$round:=$application.fundingRound
	$organisation:=$application.organisation

	$results.push({code: "deadline"; pass: ($application.submittedAt<=$round.closesOn); reason: "Submission received by deadline"})
	$results.push({code: "minimum"; pass: ($application.requestedAmount>=$round.minimumRequest); reason: "Request meets minimum"})
	$results.push({code: "maximum"; pass: ($application.requestedAmount<=$round.maximumRequest); reason: "Request is within maximum"})
	$results.push({code: "legalStatus"; pass: ($organisation.legalStatus#""); reason: "Legal status recorded"})
	$results.push({code: "bankCheck"; pass: ($organisation.bankStatus#"failed"); reason: "Bank verification is not failed"})
	$results.push({code: "attachments"; pass: ($application.documents.length>=3); reason: "Mandatory attachments supplied"})

	For each ($rule; $results)
		If (Not($rule.pass))
			$passed:=False
		End if
	End for each

	ds.startTransaction()
	Try
		$existing:=ds.EligibilityChecks.query("applicationID = :1"; $application.ID)
		$existing.drop()
		For each ($rule; $results)
			$check:=ds.EligibilityChecks.new()
			$check.applicationID:=$application.ID
			$check.ruleCode:=$rule.code
			$check.result:=Choose($rule.pass; "pass"; "fail")
			$check.checkedByUserID:=$actorUserID
			$check.checkedAt:=Current date
			$check.reason:=$rule.reason
			$status:=$check.save()
			If (Not($status.success))
				throw(1; "Eligibility check save failed")
			End if
		End for each
		$application.eligibilityStatus:=Choose($passed; "eligible"; "ineligible")
		$application.status:=Choose($passed; "assessment"; "ineligible")
		$status:=$application.save()
		If (Not($status.success))
			throw(2; "Application save failed")
		End if
		This.audit.record("Applications"; $application.ID; "eligibility.evaluated"; $actorUserID; "Eligibility assessment completed"; {}; {result: $application.eligibilityStatus}; Generate UUID)
		ds.validateTransaction()
	Catch
		ds.cancelTransaction()
		return {success: False; message: "Eligibility transaction was rolled back"}
	End try

	return {success: True; eligible: $passed; checks: $results}

