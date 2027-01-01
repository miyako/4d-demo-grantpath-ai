var $result : Object
var $file : 4D.File

$result:={\
	success: ((ds.Users.all().length=7) & (ds.Organisations.all().length=8) & (ds.Applications.all().length=8) & (ds.FundingRounds.all().length=1) & (ds.GrantAgreements.all().length=1) & (ds.Payments.all().length=1)); \
	users: ds.Users.all().length; \
	organisations: ds.Organisations.all().length; \
	applications: ds.Applications.all().length; \
	agreements: ds.GrantAgreements.all().length; \
	agreementVersion: ds.GrantAgreements.all().first().currentVersion; \
	paymentStatus: ds.Payments.all().first().status; \
	auditEvents: ds.AuditEvents.all().length}

Folder(fk logs folder).create()
$file:=Folder(fk logs folder).file("persistence.json")
$file.setText(JSON Stringify($result; *))
LOG EVENT(Into system standard outputs; JSON Stringify($result); Information message)

If (Application info.headless)
	QUIT 4D
End if
