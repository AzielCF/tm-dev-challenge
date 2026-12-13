local mundos = {
  ancho = 960, alto = 540,
  niveles = require("src.datos.niveles"),
  dia = { cielo = {0.44, 0.82, 0.96}, astro = {1, 0.91, 0.51}, texto = {0.12, 0.16, 0.28} },
  noche = { cielo = {0.12, 0.14, 0.34}, astro = {0.91, 0.95, 1}, texto = {1, 1, 1} },
}

function mundos.recorrido()
  local lista = {{x=0,y=500,w=0,h=40}}
  local tramos = {}
  local offset=0
  for _, mapa in ipairs(mundos.niveles) do
    for vuelta=1,3 do
      table.insert(tramos,mapa.mundo)
      for i,p in ipairs(mapa.plataformas) do
        if i>1 then
          local x = offset+p.x
          lista[#lista+1]={x=x,base=x,y=p.y,w=p.w,h=p.h,recorrido=p.recorrido}
        end
      end
      offset=offset+mapa.plataformas[1].w
      if vuelta<3 then
        lista[#lista+1]={x=offset-30,y=430,w=60,h=70}
      end
    end
  end
  lista[1].w=offset
  return lista,tramos,offset
end

function mundos.vista(w, h)
  local nivel = mundos
  local escala = math.min(w / nivel.ancho, h / nivel.alto)
  return escala, (w - nivel.ancho * escala) / 2, (h - nivel.alto * escala) / 2
end

return mundos
