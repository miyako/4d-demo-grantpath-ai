var $service : cs.DocumentService
var $results : Collection
var $file : 4D.File

$service:=cs.DocumentService.new()
$results:=[$service.printDecision(ds.PanelDecisions.all().first().ID); $service.printAgreement(ds.GrantAgreements.all().first().ID); $service.printPayment(ds.Payments.all().first().ID); $service.exportAudit()]

Folder(fk logs folder).create()
$file:=Folder(fk logs folder).file("documents.json")
$file.setText(JSON Stringify({success: True; documents: $results}; *))
LOG EVENT(Into system standard outputs; JSON Stringify($results); Information message)

If (Application info.headless)
	QUIT 4D
End if
