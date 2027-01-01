Class constructor()

Function exportAudit() : Object
	var $folder : 4D.Folder
	var $file : 4D.File
	var $events : cs.AuditEventsSelection
	var $event : cs.AuditEventsEntity
	var $lines : Collection
	var $line : Text

	$folder:=Folder(fk documents folder).folder("GrantPath Exports")
	$folder.create()
	$file:=$folder.file("GrantPath-Audit-"+String(Current date; "YYYY-MM-DD")+".csv")
	$lines:=["eventCode,entityType,entityID,action,actorUserID,occurredAt,reason,correlationID"]
	$events:=ds.AuditEvents.all().orderBy("occurredAt asc")
	For each ($event; $events)
		$line:=This.csv($event.eventCode)+","+This.csv($event.entityType)+","+String($event.entityID)+","+This.csv($event.actionKey)+","+String($event.actorUserID)+","+This.csv(String($event.occurredAt))+","+This.csv($event.reason)+","+This.csv($event.correlationID)
		$lines.push($line)
	End for each
	$file.setText($lines.join("\r\n"))
	return {success: $file.exists; path: $file.platformPath; count: $events.length}

Function csv($value : Text) : Text
	return "\""+Replace string($value; "\""; "\"\"")+"\""

Function printDecision($decisionID : Integer) : Object
	var $decision : cs.PanelDecisionsEntity
	var $data : Object

	$decision:=ds.PanelDecisions.get($decisionID)
	If ($decision=Null)
		return {success: False; message: "Decision not found"}
	End if
	$data:={documentTitle: "Panel decision record"; documentNumber: "PANEL-"+$decision.application.applicationCode+"-V"+String($decision.versionNo); applicationCode: $decision.application.applicationCode; projectTitle: $decision.application.title; organisation: $decision.application.organisation.legalName; rank: $decision.rankPosition; decision: $decision.decision; approvedAmount: $decision.approvedAmount; conditions: $decision.conditions; departureReason: $decision.departureReason; issuedOn: $decision.decidedAt}
	return This.printPDF("PanelDecision"; $data; $data.documentNumber+".pdf")

Function printAgreement($agreementID : Integer) : Object
	var $agreement : cs.GrantAgreementsEntity
	var $data : Object

	$agreement:=ds.GrantAgreements.get($agreementID)
	If ($agreement=Null)
		return {success: False; message: "Agreement not found"}
	End if
	$data:={documentTitle: "Grant agreement"; documentNumber: $agreement.agreementCode+"-V"+String($agreement.currentVersion); organisation: $agreement.organisationName; projectTitle: $agreement.projectTitle; approvedAmount: $agreement.approvedAmount; startDate: $agreement.startDate; endDate: $agreement.endDate; milestones: $agreement.milestones.toCollection("milestoneCode,title,dueDate,paymentAmount"); budget: $agreement.budgetLines.toCollection("categoryKey,approvedAmount"); issuedOn: Current date}
	return This.printPDF("GrantAgreement"; $data; $data.documentNumber+".pdf")

Function printPayment($paymentID : Integer) : Object
	var $payment : cs.PaymentsEntity
	var $data : Object

	$payment:=ds.Payments.get($paymentID)
	If ($payment=Null)
		return {success: False; message: "Payment not found"}
	End if
	$data:={documentTitle: "Payment authorisation"; documentNumber: $payment.paymentCode; agreementCode: $payment.agreement.agreementCode; organisation: $payment.agreement.organisationName; projectTitle: $payment.agreement.projectTitle; milestone: $payment.milestone.title; amount: $payment.amount; status: $payment.status; blockReason: $payment.blockReason; issuedOn: Current date}
	return This.printPDF("PaymentAdvice"; $data; $data.documentNumber+".pdf")

Function printPDF($formName : Text; $data : Object; $fileName : Text) : Object
	var $folder : 4D.Folder
	var $file : 4D.File
	var $height : Integer

	$folder:=Folder(fk documents folder).folder("GrantPath Documents")
	$folder.create()
	$file:=$folder.file($fileName)
	SET PRINT OPTION(Destination option; 3; $file.platformPath)
	FORM LOAD($formName)
	$height:=Print form($formName; $data; Form detail)
	FORM UNLOAD
	return {success: $file.exists; path: $file.platformPath; height: $height}

