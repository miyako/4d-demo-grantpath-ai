//%attributes = {"invisible":true}
#DECLARE($paymentID : Integer) : Object

return cs.DocumentService.new().printPayment($paymentID)

