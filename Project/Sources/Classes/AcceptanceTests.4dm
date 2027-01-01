property cases : Collection
property stage : Text

Class constructor()
	This.cases:=[]
	This.stage:="initialise"

Function check($name : Text; $condition : Boolean; $detail : Text)
	This.cases.push({name: $name; passed: $condition; detail: $detail})

Function runAll() : Object
	var $app : cs.ApplicationsEntity
	var $conflicted : cs.AssessorAssignmentsEntity
	var $scoreResult : Object
	var $round : cs.FundingRoundsEntity
	var $budgetResult : Object
	var $payment : cs.PaymentsEntity
	var $gate : Object
	var $agreement : cs.GrantAgreementsEntity
	var $variation : cs.VariationsEntity
	var $versionBefore : Integer
	var $variationResult : Object
	var $failed : Integer:=0
	var $case : Object

	This.stage:="seed"
	cs.SeedService.new().ensure()

	This.stage:="eligibility"
	$app:=ds.Applications.byCode("APP-2027-001")
	This.check("Eligibility boundary"; $app.eligibilityStatus="eligible"; "Complete in-range application is eligible")

	This.stage:="conflict exclusion"
	$conflicted:=$app.assignments.query("status = :1"; "excludedConflict").first()
	$scoreResult:=cs.AssessmentService.new().submitScores($conflicted.ID; []; $conflicted.assessorUserID)
	This.check("Conflict exclusion"; Not($scoreResult.success); "Conflicted assessor cannot submit scores")

	This.stage:="weighted scoring"
	This.check("Weighted scoring"; $app.weightedScore>0; "Conflict-free weighted scores produce a ranking value")

	This.stage:="budget ceiling"
	$round:=$app.fundingRound
	$budgetResult:=cs.PanelService.new().decide(ds.Applications.byCode("APP-2027-003").ID; 3; "approved"; $round.availableBudget; ""; "Acceptance test over-allocation"; ds.Users.query("userCode === :1"; "demo.chair").first().ID)
	This.check("Budget ceiling"; Not($budgetResult.success); "Award commitments cannot exceed round budget")

	This.stage:="payment gate"
	$payment:=ds.Payments.query("paymentCode === :1"; "PAY-2027-001").first()
	$gate:=cs.PaymentService.new().gate($payment)
	This.check("Milestone payment gate"; Not($gate.allowed); "Incomplete agreement documents block release")
	This.check("Approval segregation"; $payment.programApprovedByUserID#ds.Users.query("userCode === :1"; "demo.finance").first().ID; "Programme and finance approvers are distinct")

	This.stage:="agreement versioning"
	$agreement:=$payment.agreement
	$versionBefore:=$agreement.currentVersion
	This.stage:="create variation"
	$variation:=ds.Variations.new()
	$variation.agreementID:=$agreement.ID
	$variation.variationCode:="VAR-TEST-001"
	$variation.status:="submitted"
	$variation.reason:="Acceptance test schedule adjustment"
	$variation.requestedAt:=Current date
	$variation.save()
	This.stage:="approve variation"
	$variationResult:=cs.AgreementService.new().approveVariation($variation.ID; ds.Users.query("userCode === :1"; "demo.program").first().ID)
	This.stage:="verify variation"
	$agreement:=ds.GrantAgreements.get($agreement.ID)
	This.check("Agreement versioning"; ($variationResult.success & ($agreement.currentVersion=($versionBefore+1)) & ($agreement.versions.length>=2)); "Variation creates a new immutable agreement version")

	This.stage:="audit completeness"
	This.check("Audit completeness"; ds.AuditEvents.query("reason = :1"; "").length=0; "Every audit event carries a reason")
	This.stage:="seed idempotence"
	This.check("Seed idempotence"; Not(cs.SeedService.new().ensure().seeded); "Second seed run does not duplicate the dataset")

	This.stage:="summarise"
	For each ($case; This.cases)
		If (Not($case.passed))
			$failed+=1
		End if
	End for each
	return {success: ($failed=0); passed: This.cases.length-$failed; failed: $failed; cases: This.cases; generatedAt: String(Current date)}
