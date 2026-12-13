-- La primera plataforma de cada nivel es el suelo.
return {
  {
    mundo = "dia",
    plataformas = {
      { x = 0, y = 500, w = 960, h = 40 },
      { x = 196, y = 410, w = 204, h = 18, recorrido = 12 },
      { x = 480, y = 320, w = 200, h = 18 },
    },
  },
  {
    mundo = "noche",
    plataformas = {
      { x = 0, y = 500, w = 960, h = 40 },
      { x = 190, y = 420, w = 150, h = 18 },
      { x = 410, y = 340, w = 140, h = 18, recorrido = 22 },
      { x = 620, y = 260, w = 160, h = 18 },
    },
  },
  {
    mundo = "dia",
    plataformas = {
      { x = 0, y = 500, w = 960, h = 40 },
      { x = 210, y = 410, w = 120, h = 18 },
      { x = 400, y = 330, w = 140, h = 18 },
      { x = 610, y = 410, w = 120, h = 18, recorrido = 24 },
      { x = 800, y = 330, w = 130, h = 18 },
    },
  },
}
