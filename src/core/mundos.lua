local mundos = {
  dia = {
    ancho = 960, alto = 540,
    plataformas = {
      { x = 0, y = 500, w = 960, h = 40 },
      { x = 220, y = 410, w = 180, h = 18 },
      { x = 480, y = 320, w = 200, h = 18 },
    },
  },
}

function mundos.vista(w, h)
  local nivel = mundos.dia
  local escala = math.min(w / nivel.ancho, h / nivel.alto)
  return escala, (w - nivel.ancho * escala) / 2, (h - nivel.alto * escala) / 2
end

return mundos
