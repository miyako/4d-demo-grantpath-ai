//%attributes = {"invisible":true}
If (Form.__hop=Null)
	Form.__hop:=1
	CALL FORM(Current form window; Formula(goto_page_then_screenshot))
	return
End if

var $page : Integer
$page:=Form.__page
If ($page>1)
	FORM GOTO PAGE($page)
End if

var $window : Integer
$window:=Current form window
CALL FORM($window; Formula(screenshot_and_accept))

