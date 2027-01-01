Class constructor()

Function record($entityType : Text; $entityID : Integer; $actionKey : Text; $actorUserID : Integer; $reason : Text; $before : Object; $after : Object; $correlationID : Text) : Object
	var $event : cs.AuditEventsEntity
	var $status : Object

	If ($reason="")
		return {success: False; message: "An audit reason is required"}
	End if

	$event:=ds.AuditEvents.new()
	$event.eventCode:=Generate UUID
	$event.entityType:=$entityType
	$event.entityID:=$entityID
	$event.actionKey:=$actionKey
	$event.actorUserID:=$actorUserID
	$event.occurredAt:=Current date
	$event.reason:=$reason
	$event.beforeJSON:=JSON Stringify($before)
	$event.afterJSON:=JSON Stringify($after)
	$event.correlationID:=$correlationID
	$status:=$event.save()
	return {success: $status.success; eventCode: $event.eventCode; status: $status}

