// Capa de un OpacityGroup: se pinta sin el tinte ni la opacidad que hereda de sus padres, porque el grupo
// ya los aplica al conjunto al componerse (si no, se aplicarían dos veces y cada capa se transparentaría).
shader_type canvas_item;

void vertex() {
	COLOR = vec4(1.0);
}
