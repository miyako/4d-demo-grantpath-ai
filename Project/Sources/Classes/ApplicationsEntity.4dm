Class extends Entity

Alias organisationName organisation.legalName
Alias roundTitle fundingRound.title

Function get weightedScore() : Real
	var $completed : cs.AssessorAssignmentsSelection

	$completed:=This.assignments.query("status = :1"; "completed")
	If ($completed.length=0)
		return 0
	End if
	return $completed.scores.sum("weightedValue")/$completed.length

Function event validateSave($event : Object) : Object
	If (This.requestedAmount<0)
		return {errCode: 1; message: "Requested amount cannot be negative"; seriousError: False}
	End if
	If ((This.status#"draft") & (This.fundingRound#Null) & (This.submittedAt>This.fundingRound.closesOn) & (This.reopenedAt=Null))
		return {errCode: 2; message: "Applications are immutable after the deadline unless authorised reopening is recorded"; seriousError: False}
	End if
	return {errCode: 0}

