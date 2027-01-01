//%attributes = {"invisible":true}
#DECLARE($decisionID : Integer) : Object

return cs.DocumentService.new().printDecision($decisionID)

