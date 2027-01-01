property section : Text
property sectionTitle : Text
property searchText : Text
property statusFilter : Text
property rows : Collection
property selected : Object
property selectedPosition : Integer
property exceptions : Collection
property metrics : Object
property activity : Collection
property ranking : Collection
property paymentGate : Object

Class constructor()
	This.section:="dashboard"
	This.sectionTitle:="Accountability cockpit"
	This.searchText:=""
	This.statusFilter:=""
	This.rows:=[]
	This.selected:={}
	This.selectedPosition:=0
	This.exceptions:=[]
	This.metrics:={}
	This.activity:=[]
	This.ranking:=[]
	This.paymentGate:={}

Function showSection($section : Text)
	This.section:=$section
	Case of
		: ($section="applications")
			This.sectionTitle:="Application register"
		: ($section="agreements")
			This.sectionTitle:="Agreement register"
		: ($section="payments")
			This.sectionTitle:="Payment authorisation"
		: ($section="audit")
			This.sectionTitle:="Audit trail"
		Else
			This.section:="dashboard"
			This.sectionTitle:="Accountability cockpit"
	End case
	This.refresh()

Function refresh()
	var $search : cs.SearchService
	var $round : cs.FundingRoundsEntity
	var $payment : cs.PaymentsEntity
	var $application : cs.ApplicationsEntity
	var $agreement : cs.GrantAgreementsEntity
	var $rowPayment : cs.PaymentsEntity

	$search:=cs.SearchService.new()
	This.exceptions:=$search.exceptions()
	$round:=ds.FundingRounds.query("status = :1"; "panel").first()
	If ($round#Null)
		This.ranking:=cs.AssessmentService.new().ranking($round.ID)
		This.metrics:={roundBudget: $round.availableBudget; committed: cs.PanelService.new().committedAmount($round.ID); applications: $round.applications.length; eligible: $round.applications.query("eligibilityStatus = :1"; "eligible").length; blockedPayments: ds.Payments.query("status = :1"; "blocked").length}
	End if
	Case of
		: (This.section="agreements")
			This.rows:=[]
			For each ($agreement; ds.GrantAgreements.all().orderBy("agreementCode asc"))
				This.rows.push({kind: "agreement"; ID: $agreement.ID; reference: $agreement.agreementCode; title: $agreement.projectTitle; party: $agreement.organisationName; status: $agreement.status; amount: $agreement.approvedAmount; detail: "Version "+String($agreement.currentVersion)})
			End for each
		: (This.section="payments")
			This.rows:=[]
			For each ($rowPayment; ds.Payments.all().orderBy("requestedAt desc"))
				This.rows.push({kind: "payment"; ID: $rowPayment.ID; reference: $rowPayment.paymentCode; title: $rowPayment.agreement.projectTitle; party: $rowPayment.agreement.organisationName; status: $rowPayment.status; amount: $rowPayment.amount; detail: $rowPayment.milestone.title})
			End for each
			$payment:=ds.Payments.query("status = :1"; "blocked").first()
			If ($payment#Null)
				This.paymentGate:=cs.PaymentService.new().gate($payment)
			End if
		Else
			This.rows:=[]
			For each ($application; ds.Applications.all().orderBy("submittedAt desc"))
				If ((This.searchText="") | ($application.applicationCode=("@"+This.searchText+"@")) | ($application.title=("@"+This.searchText+"@")) | ($application.organisationName=("@"+This.searchText+"@")))
					If ((This.statusFilter="") | ($application.status=This.statusFilter))
						This.rows.push({kind: "application"; ID: $application.ID; reference: $application.applicationCode; title: $application.title; party: $application.organisationName; status: $application.status; amount: $application.requestedAmount; detail: $application.eligibilityStatus})
					End if
				End if
			End for each
	End case
	This.activity:=ds.AuditEvents.all().orderBy("occurredAt desc").toCollection("eventCode,entityType,actionKey,reason,occurredAt"; 0; 12)

Function selectCurrent()
	If (This.selected#Null)
		Case of
			: (This.selected.kind="application")
				This.selected:=ds.Applications.get(This.selected.ID)
			: (This.selected.kind="agreement")
				This.selected:=ds.GrantAgreements.get(This.selected.ID)
			: (This.selected.kind="payment")
				This.selected:=ds.Payments.get(This.selected.ID)
		End case
	End if

