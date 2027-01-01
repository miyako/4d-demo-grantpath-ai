Class constructor()

Function getJSON($cacheKey : Text; $url : Text; $maxAgeDays : Integer) : Object
	var $cache : cs.ApiCacheEntity
	var $body : Blob
	var $statusCode : Integer
	var $text : Text
	var $payload : Variant
	var $saveStatus : Object

	$cache:=ds.ApiCache.query("cacheKey === :1"; $cacheKey).first()
	If (($cache#Null) & ($cache.expiresAt>=Current date))
		return {success: True; cached: True; data: JSON Parse($cache.payloadJSON); retrievedAt: $cache.retrievedAt; provenance: $cache.provenance}
	End if

	$statusCode:=HTTP Get($url; $body)
	If (($statusCode<200) | ($statusCode>=300))
		If ($cache#Null)
			return {success: True; cached: True; stale: True; data: JSON Parse($cache.payloadJSON); retrievedAt: $cache.retrievedAt; provenance: $cache.provenance}
		End if
		return {success: False; statusCode: $statusCode; message: "Public API request failed"}
	End if

	$text:=Convert to text($body; "UTF-8")
	$payload:=JSON Parse($text)
	If ($cache=Null)
		$cache:=ds.ApiCache.new()
		$cache.cacheKey:=$cacheKey
	End if
	$cache.sourceURL:=$url
	$cache.retrievedAt:=Current date
	$cache.expiresAt:=Current date+$maxAgeDays
	$cache.statusCode:=$statusCode
	$cache.payloadJSON:=JSON Stringify($payload)
	$cache.provenance:="Retrieved from "+$url+" on "+String(Current date)
	$saveStatus:=$cache.save()
	return {success: $saveStatus.success; cached: False; data: $payload; retrievedAt: $cache.retrievedAt; provenance: $cache.provenance}

Function publicHolidays($year : Integer; $countryCode : Text) : Object
	return This.getJSON("holidays-"+String($year)+"-"+$countryCode; "https://date.nager.at/api/v3/PublicHolidays/"+String($year)+"/"+$countryCode; 30)

Function geocode($query : Text) : Object
	var $encoded : Text

	$encoded:=Replace string($query; " "; "%20")
	return This.getJSON("geocode-"+Lowercase($encoded); "https://nominatim.openstreetmap.org/search?format=json&limit=1&q="+$encoded; 180)

