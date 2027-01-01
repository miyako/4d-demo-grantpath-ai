//%attributes = {"invisible":true}
#DECLARE($agreementID : Integer) : Object

return cs.DocumentService.new().printAgreement($agreementID)

