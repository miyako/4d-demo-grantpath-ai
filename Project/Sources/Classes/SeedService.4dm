Class constructor()

Function ensure() : Object
	var $round : cs.FundingRoundsEntity

	$round:=ds.FundingRounds.query("roundCode === :1"; "CFF-CR-2027").first()
	If ($round#Null)
		return {success: True; seeded: False; roundID: $round.ID}
	End if
	return This.build()

Function build() : Object
	var $users : Object
	var $organisations : Collection
	var $round : cs.FundingRoundsEntity
	var $criteria : Collection
	var $applications : Collection
	var $status : Object

	ds.startTransaction()
	Try
		$users:=This.createUsers()
		$organisations:=This.createOrganisations()
		$round:=This.createRound()
		$criteria:=This.createCriteria($round.ID)
		$applications:=This.createApplications($round.ID; $organisations)
		This.createAssessments($applications; $criteria; $users)
		This.createAwards($applications; $users)
		This.createPreferences()
		This.createAuditSeed($users.program.ID)
		ds.validateTransaction()
	Catch
		ds.cancelTransaction()
		return {success: False; message: "Demonstration data transaction was rolled back"}
	End try

	$status:=cs.PaymentService.new().release(ds.Payments.query("paymentCode === :1"; "PAY-2027-001").first().ID; $users.finance.ID; "Initial payment release attempt")
	return {success: True; seeded: True; roundID: $round.ID; paymentGateDemonstrated: Not($status.success)}

Function createUsers() : Object
	var $rows : Collection
	var $row : Object
	var $entity : cs.UsersEntity
	var $result : Object:={}

	$rows:=[\
		{code: "demo.program"; name: "Maya Chen"; role: "programmeOfficer"; email: "maya.chen@example.org"}; \
		{code: "demo.assessor1"; name: "Alex Morgan"; role: "assessor"; email: "alex.morgan@example.org"}; \
		{code: "demo.assessor2"; name: "Priya Nair"; role: "assessor"; email: "priya.nair@example.org"}; \
		{code: "demo.assessor3"; name: "Jon Bell"; role: "assessor"; email: "jon.bell@example.org"}; \
		{code: "demo.chair"; name: "Elena Rossi"; role: "panelChair"; email: "elena.rossi@example.org"}; \
		{code: "demo.finance"; name: "Samuel Wright"; role: "financeOfficer"; email: "samuel.wright@example.org"}; \
		{code: "demo.audit"; name: "Nadia Okafor"; role: "auditor"; email: "nadia.okafor@example.org"}]

	For each ($row; $rows)
		$entity:=ds.Users.new()
		$entity.userCode:=$row.code
		$entity.displayName:=$row.name
		$entity.roleKey:=$row.role
		$entity.email:=$row.email
		$entity.active:=True
		$entity.save()
		Case of
			: ($row.role="programmeOfficer")
				$result.program:=$entity
			: ($row.role="panelChair")
				$result.chair:=$entity
			: ($row.role="financeOfficer")
				$result.finance:=$entity
			: ($row.code="demo.assessor1")
				$result.assessor1:=$entity
			: ($row.code="demo.assessor2")
				$result.assessor2:=$entity
			: ($row.code="demo.assessor3")
				$result.assessor3:=$entity
		End case
	End for each
	return $result

Function createOrganisations() : Collection
	var $rows : Collection
	var $row : Object
	var $entity : cs.OrganisationsEntity
	var $contact : cs.ContactsEntity
	var $result : Collection:=[]
	var $i : Integer:=0

	$rows:=[\
		{code: "ORG-001"; legal: "Harbour Neighbourhood Collective"; trading: "Harbour Commons"; status: "registeredCharity"; bank: "verified"; address: "18 Dock Lane, Bristol"}; \
		{code: "ORG-002"; legal: "Northfield Youth Cooperative"; trading: "Northfield Youth"; status: "communityBenefitSociety"; bank: "verified"; address: "74 Orchard Road, Leeds"}; \
		{code: "ORG-003"; legal: "Riverside Food Partnership"; trading: "Riverside Pantry"; status: "charitableIncorporatedOrganisation"; bank: "pending"; address: "5 Mill Street, Nottingham"}; \
		{code: "ORG-004"; legal: "Meadow Skills Trust"; trading: "Meadow Works"; status: "registeredCharity"; bank: "verified"; address: "41 Grove Avenue, Sheffield"}; \
		{code: "ORG-005"; legal: "Eastgate Climate Network"; trading: "Eastgate Green"; status: "companyLimitedByGuarantee"; bank: "verified"; address: "9 Foundry Walk, Newcastle"}; \
		{code: "ORG-006"; legal: "Stonebridge Family Centre"; trading: "Stonebridge Together"; status: "registeredCharity"; bank: "failed"; address: "112 High Street, Birmingham"}; \
		{code: "ORG-007"; legal: "Lakeside Access Alliance"; trading: "Open Lakeside"; status: "communityInterestCompany"; bank: "verified"; address: "22 Station View, Manchester"}; \
		{code: "ORG-008"; legal: "Cedar Arts Exchange"; trading: "Cedar Exchange"; status: "charitableIncorporatedOrganisation"; bank: "verified"; address: "6 Market Court, Exeter"}]

	For each ($row; $rows)
		$i+=1
		$entity:=ds.Organisations.new()
		$entity.orgCode:=$row.code
		$entity.legalName:=$row.legal
		$entity.tradingName:=$row.trading
		$entity.legalStatus:=$row.status
		$entity.registrationNumber:="REG-"+String(27000+$i)
		$entity.bankStatus:=$row.bank
		$entity.relatedPartyDeclared:=($i=2)
		$entity.address:=$row.address
		$entity.latitude:=51.4+($i/10)
		$entity.longitude:=-2.5+($i/20)
		$entity.save()
		$result.push($entity)

		$contact:=ds.Contacts.new()
		$contact.organisationID:=$entity.ID
		$contact.fullName:=Choose($i%2=0; "Jordan Patel"; "Taylor Evans")+" "+String($i)
		$contact.positionTitle:="Programme Director"
		$contact.email:="contact"+String($i)+"@example.org"
		$contact.phone:="+44 20 7000 "+String(1000+$i)
		$contact.primaryContact:=True
		$contact.save()
	End for each
	return $result

Function createRound() : cs.FundingRoundsEntity
	var $round : cs.FundingRoundsEntity

	$round:=ds.FundingRounds.new()
	$round.roundCode:="CFF-CR-2027"
	$round.title:="Community Resilience Fund 2027"
	$round.status:="panel"
	$round.opensOn:=Current date-90
	$round.closesOn:=Current date-20
	$round.availableBudget:=500000
	$round.minimumRequest:=25000
	$round.maximumRequest:=250000
	$round.eligibilityRules:="Registered community-purpose organisation; request within limits; complete governance, budget and safeguarding evidence."
	$round.requiredAttachments:="Constitution; latest accounts; project budget"
	$round.save()
	return $round

Function createCriteria($roundID : Integer) : Collection
	var $rows : Collection
	var $row : Object
	var $entity : cs.CriteriaEntity
	var $result : Collection:=[]

	$rows:=[\
		{code: "NEED"; title: "Community need"; weight: 30; guidance: "Evidence of material need and affected communities"}; \
		{code: "IMPACT"; title: "Expected impact"; weight: 30; guidance: "Specific, measurable and durable outcomes"}; \
		{code: "DELIVERY"; title: "Delivery confidence"; weight: 25; guidance: "Governance, partnerships and delivery capability"}; \
		{code: "VALUE"; title: "Value for money"; weight: 15; guidance: "Proportionate costs and realistic assumptions"}]

	For each ($row; $rows)
		$entity:=ds.Criteria.new()
		$entity.fundingRoundID:=$roundID
		$entity.criterionCode:=$row.code
		$entity.title:=$row.title
		$entity.weight:=$row.weight
		$entity.maxScore:=5
		$entity.guidance:=$row.guidance
		$entity.save()
		$result.push($entity)
	End for each
	return $result

Function createApplications($roundID : Integer; $organisations : Collection) : Collection
	var $titles : Collection
	var $summaries : Collection
	var $amounts : Collection
	var $result : Collection:=[]
	var $application : cs.ApplicationsEntity
	var $document : cs.ApplicationDocumentsEntity
	var $i : Integer
	var $d : Integer

	$titles:=["Harbour Resilience Hubs"; "Northfield Youth Retrofit"; "Riverside Food Security Network"; "Meadow Digital Skills Bus"; "Eastgate Heatwave Neighbours"; "Stonebridge Family Wellbeing"; "Lakeside Inclusive Trails"; "Cedar Creative Recovery"]
	$summaries:=["Three neighbourhood hubs combining emergency planning, volunteering and shared equipment."; "Youth-led retrofit training and practical improvements to community buildings."; "A coordinated food resilience network with local growers and community kitchens."; "A mobile skills programme taking digital access and mentoring to isolated estates."; "A resident-led heatwave preparedness and vulnerable-neighbour support network."; "Integrated family wellbeing navigation and peer-support sessions."; "Accessible trail improvements, equipment loans and volunteer guides."; "Creative recovery studios supporting community connection and wellbeing."]
	$amounts:=[210000; 145000; 175000; 92000; 68000; 260000; 78000; 54000]

	For ($i; 0; $titles.length-1)
		$application:=ds.Applications.new()
		$application.applicationCode:="APP-2027-"+String($i+1; "000")
		$application.fundingRoundID:=$roundID
		$application.organisationID:=$organisations[$i].ID
		$application.title:=$titles[$i]
		$application.summary:=$summaries[$i]
		$application.requestedAmount:=$amounts[$i]
		$application.submittedAt:=Current date-30+$i
		$application.status:=Choose($i=5; "ineligible"; "assessment")
		$application.eligibilityStatus:=Choose($i=5; "ineligible"; "eligible")
		$application.reopenReason:=""
		$application.versionNo:=1
		$application.save()
		$result.push($application)

		For ($d; 1; 3)
			$document:=ds.ApplicationDocuments.new()
			$document.applicationID:=$application.ID
			$document.documentType:=Choose($d=1; "constitution"; Choose($d=2; "accounts"; "projectBudget"))
			$document.fileName:=$application.applicationCode+"-"+$document.documentType+".pdf"
			$document.receivedAt:=$application.submittedAt
			$document.verified:=($i#5)
			$document.sha256:="demo-"+Generate UUID
			$document.save()
		End for
	End for
	return $result

Function createAssessments($applications : Collection; $criteria : Collection; $users : Object)
	var $applicationIndex : Integer
	var $assessors : Collection
	var $assessor : cs.UsersEntity
	var $assignment : cs.AssessorAssignmentsEntity
	var $conflict : cs.ConflictDeclarationsEntity
	var $criterion : cs.CriteriaEntity
	var $score : cs.ScoresEntity
	var $value : Real

	$assessors:=[$users.assessor1; $users.assessor2; $users.assessor3]
	For ($applicationIndex; 0; 2)
		For each ($assessor; $assessors)
			$assignment:=ds.AssessorAssignments.new()
			$assignment.applicationID:=$applications[$applicationIndex].ID
			$assignment.assessorUserID:=$assessor.ID
			$assignment.status:="completed"
			$assignment.assignedAt:=Current date-18
			$assignment.completedAt:=Current date-12
			If (($applicationIndex=0) & ($assessor.ID=$users.assessor1.ID))
				$assignment.status:="excludedConflict"
				$assignment.completedAt:=Null
			End if
			$assignment.save()

			If ($assignment.status="excludedConflict")
				$conflict:=ds.ConflictDeclarations.new()
				$conflict.assignmentID:=$assignment.ID
				$conflict.declared:=True
				$conflict.conflictType:="priorAdvisoryRole"
				$conflict.reason:="The assessor advised the applicant on governance during the previous year."
				$conflict.declaredAt:=Current date-17
				$conflict.resolution:="Excluded from scoring and panel vote for this application."
				$conflict.save()
			Else
				For each ($criterion; $criteria)
					$value:=5-($applicationIndex/2)
					If ($assessor.ID=$users.assessor3.ID)
						$value-=0.5
					End if
					$score:=ds.Scores.new()
					$score.assignmentID:=$assignment.ID
					$score.criterionID:=$criterion.ID
					$score.scoreValue:=$value
					$score.weightedValue:=($value/$criterion.maxScore)*$criterion.weight
					$score.comments:="Evidence reviewed against "+$criterion.title+"."
					$score.evidenceReference:=$applications[$applicationIndex].applicationCode+"-EVIDENCE"
					$score.submittedAt:=Current date-12
					$score.save()
				End for each
			End if
		End for each
	End for

Function createAwards($applications : Collection; $users : Object)
	var $decision : cs.PanelDecisionsEntity
	var $agreement : cs.GrantAgreementsEntity
	var $version : cs.AgreementVersionsEntity
	var $milestone : cs.MilestonesEntity
	var $evidence : cs.MilestoneEvidenceEntity
	var $payment : cs.PaymentsEntity
	var $budget : cs.BudgetLinesEntity
	var $i : Integer

	For ($i; 0; 2)
		$decision:=ds.PanelDecisions.new()
		$decision.applicationID:=$applications[$i].ID
		$decision.rankPosition:=$i+1
		$decision.decision:=Choose($i<2; "approved"; "reserve")
		$decision.approvedAmount:=Choose($i=0; 210000; Choose($i=1; 145000; 0))
		$decision.conditions:=Choose($i=0; "Complete safeguarding schedule and confirm insurance before first payment."; "Provide final venue agreement before first payment.")
		$decision.departureReason:=Choose($i=1; "Funded below first-ranked amount to preserve portfolio reach."; "")
		$decision.decidedByUserID:=$users.chair.ID
		$decision.decidedAt:=Current date-8
		$decision.versionNo:=1
		$decision.save()
		$applications[$i].status:=Choose($i<2; "awarded"; "reserve")
		$applications[$i].save()
	End for

	$agreement:=ds.GrantAgreements.new()
	$agreement.agreementCode:="AGR-2027-001"
	$agreement.applicationID:=$applications[0].ID
	$agreement.status:="issued"
	$agreement.approvedAmount:=210000
	$agreement.startDate:=Current date+10
	$agreement.endDate:=Current date+375
	$agreement.currentVersion:=1
	$agreement.documentsComplete:=False
	$agreement.financeVerified:=True
	$agreement.save()

	$version:=ds.AgreementVersions.new()
	$version.agreementID:=$agreement.ID
	$version.versionNo:=1
	$version.issuedAt:=Current date-5
	$version.issuedByUserID:=$users.program.ID
	$version.changeReason:="Initial executed agreement"
	$version.snapshotJSON:=JSON Stringify({approvedAmount: 210000; conditions: "Complete safeguarding schedule and confirm insurance before first payment."; milestones: 3})
	$version.documentNumber:="AGR-2027-001-V1"
	$version.save()

	For ($i; 1; 3)
		$milestone:=ds.Milestones.new()
		$milestone.agreementID:=$agreement.ID
		$milestone.milestoneCode:="MS-2027-00"+String($i)
		$milestone.title:=Choose($i=1; "Mobilisation and governance"; Choose($i=2; "Six-month delivery review"; "Final outcomes and acquittal"))
		$milestone.dueDate:=Current date+(90*$i)
		$milestone.status:=Choose($i=1; "submitted"; "scheduled")
		$milestone.paymentAmount:=Choose($i=1; 70000; Choose($i=2; 80000; 60000))
		$milestone.requiresProgramApproval:=True
		$milestone.requiresFinanceApproval:=True
		$milestone.programApproved:=($i=1)
		$milestone.financeApproved:=($i=1)
		$milestone.save()

		If ($i=1)
			$evidence:=ds.MilestoneEvidence.new()
			$evidence.milestoneID:=$milestone.ID
			$evidence.evidenceType:="mobilisationPack"
			$evidence.fileName:="AGR-2027-001-mobilisation.pdf"
			$evidence.submittedAt:=Current date-1
			$evidence.reviewStatus:="approved"
			$evidence.reviewReason:="Delivery plan and governance evidence accepted."
			$evidence.reviewedByUserID:=$users.program.ID
			$evidence.save()

			$payment:=ds.Payments.new()
			$payment.paymentCode:="PAY-2027-001"
			$payment.agreementID:=$agreement.ID
			$payment.milestoneID:=$milestone.ID
			$payment.amount:=70000
			$payment.status:="pending"
			$payment.requestedAt:=Current date
			$payment.programApprovedByUserID:=$users.program.ID
			$payment.blockReason:=""
			$payment.save()
		End if
	End for

	For ($i; 1; 4)
		$budget:=ds.BudgetLines.new()
		$budget.agreementID:=$agreement.ID
		$budget.categoryKey:=Choose($i=1; "staff"; Choose($i=2; "premises"; Choose($i=3; "equipment"; "programme")))
		$budget.approvedAmount:=Choose($i=1; 90000; Choose($i=2; 42000; Choose($i=3; 28000; 50000)))
		$budget.spentAmount:=0
		$budget.versionNo:=1
		$budget.save()
	End for

Function createPreferences()
	var $preferences : Object

	$preferences:={userCode: "demo.program"; appearance: "system"; themeKey: "civic"; accentKey: "teal"; density: "comfortable"; landingPage: "dashboard"; savedSearchesJSON: "[{\"name\":\"Blocked payments\",\"section\":\"payments\",\"status\":\"blocked\"}]"; dashboardJSON: "{\"showBudget\":true,\"showExceptions\":true}"}
	cs.PreferencesService.new().save($preferences)

Function createAuditSeed($actorUserID : Integer)
	var $audit : cs.AuditService
	var $application : cs.ApplicationsEntity
	var $payment : cs.PaymentsEntity

	$audit:=cs.AuditService.new()
	$application:=ds.Applications.query("applicationCode === :1"; "APP-2027-001").first()
	$payment:=ds.Payments.query("paymentCode === :1"; "PAY-2027-001").first()
	$audit.record("Applications"; $application.ID; "application.submitted"; $actorUserID; "Complete application received before deadline"; {}; {status: "submitted"}; "DEMO-SCENARIO-2027")
	$audit.record("AssessorAssignments"; $application.assignments.first().ID; "conflict.declared"; $actorUserID; "Prior advisory relationship declared"; {}; {status: "excludedConflict"}; "DEMO-SCENARIO-2027")
	$audit.record("Applications"; $application.ID; "panel.approved"; $actorUserID; "Panel approved award following conflict exclusion"; {}; {approvedAmount: 210000}; "DEMO-SCENARIO-2027")
	$audit.record("Payments"; $payment.ID; "payment.requested"; $actorUserID; "First instalment requested"; {}; {amount: 70000}; "DEMO-SCENARIO-2027")

