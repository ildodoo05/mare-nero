class_name Isola
extends Node3D
## Terreno dell'isola: quota del suolo a una distanza dal centro.
## Deve combaciare con le forme in scenes/isola.tscn:
## prato piatto in cima (r<=7.5), fianco del prato, poi la cupola di sabbia
## (sfera raggio 14 scalata y 0.18, centro a y=-0.9).

const R_PRATO := 7.5
const R_FIANCO := 9.5
const R_RIVA := 13.2
const Y_PRATO := 1.85
const Y_FIANCO := 0.95


func quota(punto_mondo: Vector3) -> float:
	var loc := to_local(punto_mondo)
	var r := Vector2(loc.x, loc.z).length()
	if r > R_RIVA:
		return -999.0
	if r <= R_PRATO:
		return Y_PRATO
	if r <= R_FIANCO:
		return lerpf(Y_PRATO, Y_FIANCO, (r - R_PRATO) / (R_FIANCO - R_PRATO))
	var t := r / 14.0
	return -0.9 + 2.52 * sqrt(maxf(0.0, 1.0 - t * t))
