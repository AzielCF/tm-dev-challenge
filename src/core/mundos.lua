local mundos = {
  ancho = 960, alto = 540,
  niveles = require("src.datos.niveles"),
  dia = { cielo = {0.44, 0.82, 0.96}, astro = {1, 0.91, 0.51}, texto = {0.12, 0.16, 0.28} },
  noche = { cielo = {0.12, 0.14, 0.34}, astro = {0.91, 0.95, 1}, texto = {1, 1, 1} },
}

function mundos.vista(w, h)
  local nivel = mundos
  local escala = math.min(w / nivel.ancho, h / nivel.alto)
  return escala, (w - nivel.ancho * escala) / 2, (h - nivel.alto * escala) / 2
end

return mundos
