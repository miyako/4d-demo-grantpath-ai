Class constructor()

Function load($userCode : Text) : Object
	var $entity : cs.AppPreferencesEntity

	$entity:=ds.AppPreferences.query("userCode === :1"; $userCode).first()
	If ($entity=Null)
		return {userCode: $userCode; appearance: "system"; themeKey: "civic"; accentKey: "teal"; density: "comfortable"; landingPage: "dashboard"; savedSearchesJSON: "[]"; dashboardJSON: "{}"}
	End if
	return {userCode: $entity.userCode; appearance: $entity.appearance; themeKey: $entity.themeKey; accentKey: $entity.accentKey; density: $entity.density; landingPage: $entity.landingPage; savedSearchesJSON: $entity.savedSearchesJSON; dashboardJSON: $entity.dashboardJSON}

Function save($preferences : Object) : Object
	var $entity : cs.AppPreferencesEntity
	var $status : Object

	$entity:=ds.AppPreferences.query("userCode === :1"; $preferences.userCode).first()
	If ($entity=Null)
		$entity:=ds.AppPreferences.new()
		$entity.userCode:=$preferences.userCode
	End if
	$entity.appearance:=$preferences.appearance
	$entity.themeKey:=$preferences.themeKey
	$entity.accentKey:=$preferences.accentKey
	$entity.density:=$preferences.density
	$entity.landingPage:=$preferences.landingPage
	$entity.savedSearchesJSON:=$preferences.savedSearchesJSON
	$entity.dashboardJSON:=$preferences.dashboardJSON
	$status:=$entity.save()
	return {success: $status.success; status: $status}

