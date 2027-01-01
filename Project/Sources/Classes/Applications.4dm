Class extends DataClass

Function byCode($code : Text) : cs.ApplicationsEntity
	return This.query("applicationCode === :1"; $code).first()

Function active() : cs.ApplicationsSelection
	return This.query("status IN :1"; ["submitted"; "assessment"; "panel"; "awarded"])

