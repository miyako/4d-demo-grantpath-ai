property audit : cs.AuditService

Class constructor()
	This.audit:=cs.AuditService.new()

Function declareConflict($assignmentID : Integer; $conflictType : Text; $reason : Text; $actorUserID : Integer) : Object
	var $assignment : cs.AssessorAssignmentsEntity
	var $conflict : cs.ConflictDeclarationsEntity
	var $status : Object

	$assignment:=ds.AssessorAssignments.get($assignmentID)
	If ($assignment=Null)
		return {success: False; message: "Assignment not found"}
	End if
	If ($reason="")
		return {success: False; message: "Conflict reason is required"}
	End if

	ds.startTransaction()
	Try
		$conflict:=ds.ConflictDeclarations.new()
		$conflict.assignmentID:=$assignment.ID
		$conflict.declared:=True
		$conflict.conflictType:=$conflictType
		$conflict.reason:=$reason
		$conflict.declaredAt:=Current date
		$status:=$conflict.save()
		If (Not($status.success))
			throw(1; "Conflict save failed")
		End if
		$assignment.status:="excludedConflict"
		$status:=$assignment.save()
		If (Not($status.success))
			throw(2; "Assignment save failed")
		End if
		This.audit.record("AssessorAssignments"; $assignment.ID; "conflict.declared"; $actorUserID; $reason; {}; {status: "excludedConflict"}; Generate UUID)
		ds.validateTransaction()
	Catch
		ds.cancelTransaction()
		return {success: False; message: "Conflict declaration was rolled back"}
	End try

	return {success: True; assignmentID: $assignment.ID}

Function submitScores($assignmentID : Integer; $scores : Collection; $actorUserID : Integer) : Object
	var $assignment : cs.AssessorAssignmentsEntity
	var $conflict : cs.ConflictDeclarationsEntity
	var $row : Object
	var $criterion : cs.CriteriaEntity
	var $score : cs.ScoresEntity
	var $status : Object
	var $existing : cs.ScoresSelection

	$assignment:=ds.AssessorAssignments.get($assignmentID)
	If ($assignment=Null)
		return {success: False; message: "Assignment not found"}
	End if
	$conflict:=ds.ConflictDeclarations.query("assignmentID = :1 and declared = true"; $assignmentID).first()
	If ($conflict#Null)
		return {success: False; message: "A conflicted assessor cannot score this application"}
	End if
	If ($assignment.application.eligibilityStatus#"eligible")
		return {success: False; message: "Only eligible applications can be scored"}
	End if

	ds.startTransaction()
	Try
		$existing:=ds.Scores.query("assignmentID = :1"; $assignmentID)
		$existing.drop()
		For each ($row; $scores)
			$criterion:=ds.Criteria.get($row.criterionID)
			If (($criterion=Null) | ($row.value<0) | ($row.value>$criterion.maxScore))
				throw(3; "Invalid score row")
			End if
			$score:=ds.Scores.new()
			$score.assignmentID:=$assignmentID
			$score.criterionID:=$criterion.ID
			$score.scoreValue:=$row.value
			$score.weightedValue:=($row.value/$criterion.maxScore)*$criterion.weight
			$score.comments:=$row.comments
			$score.evidenceReference:=$row.evidenceReference
			$score.submittedAt:=Current date
			$status:=$score.save()
			If (Not($status.success))
				throw(4; "Score save failed")
			End if
		End for each
		$assignment.status:="completed"
		$assignment.completedAt:=Current date
		$status:=$assignment.save()
		If (Not($status.success))
			throw(5; "Assignment completion save failed")
		End if
		This.audit.record("AssessorAssignments"; $assignment.ID; "scores.submitted"; $actorUserID; "Assessment submitted"; {}; {scoreCount: $scores.length}; Generate UUID)
		ds.validateTransaction()
	Catch
		ds.cancelTransaction()
		return {success: False; message: "Scoring transaction was rolled back"}
	End try

	return {success: True; weightedTotal: $assignment.scores.sum("weightedValue")}

Function ranking($fundingRoundID : Integer) : Collection
	var $rows : Collection:=[]
	var $applications : cs.ApplicationsSelection
	var $application : cs.ApplicationsEntity
	var $completed : cs.AssessorAssignmentsSelection
	var $scoreTotal : Real

	$applications:=ds.Applications.query("fundingRoundID = :1 and eligibilityStatus = :2"; $fundingRoundID; "eligible")
	For each ($application; $applications)
		$completed:=$application.assignments.query("status = :1"; "completed")
		$scoreTotal:=$completed.scores.sum("weightedValue")
		If ($completed.length>0)
			$scoreTotal:=$scoreTotal/$completed.length
		End if
		$rows.push({applicationID: $application.ID; applicationCode: $application.applicationCode; title: $application.title; organisation: $application.organisation.legalName; requestedAmount: $application.requestedAmount; score: $scoreTotal})
	End for each
	return $rows.orderBy("score desc")

