extends Node
class_name GridCoords

var _coordX : int
var _coordY : int

func _init():
    _coordX = 0
    _coordY = 0
    pass


func SetX(x : int):
    _coordX = x
    pass

func SetY(y : int):
    _coordY = y
    pass

func SetCoords(x : int, y : int):
    _coordX = x
    _coordY = y
    pass

func GetX()-> int :
    return _coordX
    
func GetY()-> int :
    return _coordY

