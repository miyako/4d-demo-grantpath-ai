Class constructor()

Function global($text : Text; $status : Text; $minimum : Real; $maximum : Real) : Collection
	var $needle : Text
	var $selection : cs.ApplicationsSelection

	$needle:="@"+$text+"@"
	If ($text="")
		$selection:=ds.Applications.all()
	Else
		$selection:=ds.Applications.query("applicationCode = :1 or title = :1 or organisation.legalName = :1"; $needle)
	End if
	If ($status#"")
		$selection:=$selection.query("status = :1"; $status)
	End if
	If ($minimum>0)
		$selection:=$selection.query("requestedAmount >= :1"; $minimum)
	End if
	If ($maximum>0)
		$selection:=$selection.query("requestedAmount <= :1"; $maximum)
	End if
	return $selection.orderBy("submittedAt desc").toCollection("ID,applicationCode,title,status,eligibilityStatus,requestedAmount,organisation.legalName")

Function exceptions() : Collection
	var $rows : Collection:=[]
	var $payment : cs.PaymentsEntity
	var $application : cs.ApplicationsEntity

	For each ($payment; ds.Payments.query("status = :1"; "blocked"))
		$rows.push({kind: "payment"; severity: "high"; reference: $payment.paymentCode; title: $payment.agreement.application.title; reason: $payment.blockReason})
	End for each
	For each ($application; ds.Applications.query("eligibilityStatus = :1"; "ineligible"))
		$rows.push({kind: "eligibility"; severity: "medium"; reference: $application.applicationCode; title: $application.title; reason: "Eligibility checks failed"})
	End for each
	return $rows

