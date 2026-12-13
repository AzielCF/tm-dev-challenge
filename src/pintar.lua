-- Lo que se ve. Nada de lógica aquí: si una decisión del juego acaba en este
-- fichero, deja de poder probarse sin abrir una ventana.
local pintar = {}
local assets = require("src.core.assets")
local mundos = require("src.core.mundos")
local g = love.graphics

local function pollito(j)
  local sprite = assets.pollito
  g.push()
  g.translate(math.floor(j.x) + (j.izquierda and j.w or 0), math.floor(j.y))
  g.scale(j.izquierda and -2 or 2, 2)
  for y, fila in ipairs(sprite.pixeles) do
    for x = 1, #fila do
      local color = sprite.colores[fila:sub(x, x)]
      if color then
        g.setColor(color)
        g.rectangle("fill", x - 1, y - 1, 1, 1)
      end
    end
  end
  g.pop()
end

local function combate(m)
  for _, e in ipairs(m.enemigos or {}) do
    for y, fila in ipairs(assets.cangrejo) do
      for x = 1, #fila do
        local c = fila:sub(x,x)
        if c ~= "." then
          if c == "r" then g.setColor(0.94,0.15,0.13) else g.setColor(0.12,0.06,0.16) end
          g.rectangle("fill", math.floor(e.x)+(x-1)*3, e.y+2+(y-1)*3, 3, 3)
        end
      end
    end
  end
  g.setColor(1,0.84,0.08)
  for _, d in ipairs(m.disparos or {}) do g.rectangle("fill",d.x,d.y,d.w,d.h,3) end
  local h = m.huevo
  if h then
    local function explosion(y,t)
      if t > 0.32 then return end
      for i = 1, 12 do
        g.rectangle("fill",h.x+11+math.cos(i*0.524)*t*130,y+16+math.sin(i*0.524)*t*130,6,6)
      end
    end
    explosion(h.origen,h.edad)
    g.setColor(1,1,0.9)
    if (h.rotura or 0) < 0.28 then g.ellipse("fill",h.x+14,h.y+22,10,14)
    else explosion(h.y,h.rotura-0.28) end
  elseif m.estado == "jugando" and math.floor(m.proteccion*10)%2 == 0 then
    pollito(m.jugador)
  end
end

function pintar.enBoton(px,py)
  local s,x,y = mundos.vista(g.getDimensions())
  return px >= x+380*s and px <= x+580*s and py >= y+250*s and py <= y+296*s
end

local titulos = {menu="PIOS BATTLE",victoria="¡VICTORIA!",derrota="FIN DE PARTIDA"}
local function menu(m)
  g.setColor(0.09,0.08,0.22,0.94)
  g.rectangle("fill",300,124,360,188,12)
  g.setColor(1,0.88,0.24)
  g.printf(titulos[m.estado],300,145,120,"center",0,3,3)
  g.setColor(1,1,1)
  g.printf("Sobrevive 60 segundos · X dispara maíz",300,206,360,"center")
  g.setColor(1,0.79,0.13)
  g.rectangle("fill",380,250,200,46,6)
  g.setColor(0.13,0.08,0.21)
  g.printf("JUGAR",380,258,100,"center",0,2,2)
  pollito({x=80,y=464})
end

local function paisaje(tema)
  g.setColor(tema.cielo)
  g.rectangle("fill", 0, 0, 960, 540)
  g.setColor(tema.astro)
  g.circle("fill", 764, 106, 48)
  for i = 0, 3 do
    local x, y = 52 + i * 264, 100 + i % 2 * 62
    g.setColor(0.96, 1, 1)
    g.rectangle("fill", x, y, 108, 16)
    g.rectangle("fill", x + 16, y - 16, 72, 16)
    g.rectangle("fill", x + 40, y - 28, 32, 12)
  end
  for x = 0, 959, 12 do
    g.setColor(0.32, 0.70, 0.73)
    g.rectangle("fill", x, 360 + 12 * math.floor(4 * math.sin(x / 72)), 12, 240)
    g.setColor(0.22, 0.59, 0.51)
    g.rectangle("fill", x, 436 + 8 * math.floor(3 * math.cos(x / 42)), 12, 140)
  end
end

function pintar.mundo(m)
  love.graphics.clear(0.07, 0.08, 0.11)

  local escala, x, y = mundos.vista(g.getDimensions())
  if escala <= 0 then return end
  g.setScissor(x, y, m.ancho * escala, m.alto * escala)
  g.translate(x, y)
  g.scale(escala)
  local tema = mundos[m.mundo]
  paisaje(tema)
  for _, p in ipairs(m.plataformas) do
    g.setColor(0.24, 0.16, 0.25)
    g.rectangle("fill", p.x, p.y, p.w, p.h)
    g.setColor(0.61, 0.33, 0.23)
    g.rectangle("fill", p.x + 2, p.y + 6, p.w - 4, p.h - 8)
    g.setColor(0.68, 0.92, 0.26)
    g.rectangle("fill", p.x, p.y, p.w, 6)
    g.setColor(0.30, 0.62, 0.21)
    for px = p.x, p.x + p.w - 10, 16 do
      g.rectangle("fill", px, p.y + 6, 10, 4)
    end
  end

  if m.estado == "jugando" then
    combate(m)
    g.setColor(tema.texto)
    g.print(("VIDAS %d    BAJAS %d    RÉCORD %d    %d s    X dispara"):format(
      m.vidas,m.bajas,m.record,math.max(0,math.ceil(60-m.tiempo))),14,38,0,1.4,1.4)
  elseif m.estado then menu(m)
    g.setColor(1,1,1)
    g.printf("Récord de bajas: " .. m.record,300,226,360,"center")
  else pollito(m.jugador) end

  love.graphics.setColor(tema.texto)
  love.graphics.print(
    "PIOS BATTLE · Nivel " .. m.nivel .. " · N cambia nivel · A/D · espacio salta · R reinicia · C copia · E entrega ya · " ..
    "F5 recarga tu código · TAB esconde el panel", 14, 12)
  love.graphics.setColor(1, 1, 1)
end

-- Cuánto está bajada la lista de requisitos, y cuánto se puede bajar.
pintar.scroll = 0
pintar.maxScroll = 0

--- La rueda del ratón mueve la lista. 40 px por muesca.
function pintar.rueda(dy)
  pintar.scroll = math.max(0, math.min(pintar.maxScroll, pintar.scroll - dy * 40))
end

function pintar.requisitos(R, copiado)
  local x, y, w = love.graphics.getWidth() - 360, 50, 346
  love.graphics.setColor(0, 0, 0, 0.72)
  love.graphics.rectangle("fill", x, y, w, love.graphics.getHeight() - y - 20, 8)

  love.graphics.setColor(0.65, 0.72, 0.85)
  if R.estado == "abriendo" then
    love.graphics.printf("Abriendo tu partida…", x + 14, y + 14, w - 28)
  elseif not R.run then
    love.graphics.printf(
      "Sin partida abierta.\n\nArranca con:\n  love . --run TU@CORREO --clave TU_CLAVE\n\n" ..
      "La clave te llegó al postular.", x + 14, y + 14, w - 28)
  else
    -- El reloj primero y grande: es el dato que gobierna todas las decisiones de
    -- la siguiente media hora.
    love.graphics.setColor(1, 1, 1)
    love.graphics.printf(R.sincronizado and R.reloj() or "--:--:--", x + 14, y + 12, w - 28)
    -- Lo que queda, al lado: el tiempo transcurrido informa, el que falta decide.
    local quedan = R.sincronizado and R.restante() or "preguntando al servidor"
    love.graphics.setColor(quedan == "se acabó" and 0.9 or 0.55,
                           quedan == "se acabó" and 0.45 or 0.62,
                           quedan == "se acabó" and 0.35 or 0.75)
    love.graphics.printf(("(%s)"):format(quedan), x + 90, y + 12, w - 28)
    love.graphics.setColor(0.55, 0.62, 0.75)
    love.graphics.printf(
      ("empezaste a las %s · tienes %d min%s"):format(
        R.horaInicio or "—", R.base,
        R.decision == "seguir" and (" + " .. R.prorroga) or ""),
      x + 14, y + 34, w - 28)
    love.graphics.printf(
      R.sincronizado and ("%s · quedan %d por llegar"):format(R.run, R.pendientes)
        or (R.run .. " · sincronizando…"),
      x + 14, y + 52, w - 28)
    -- La ayuda puede ocupar una línea o dos según el ancho de la ventana, así
    -- que se mide: con una altura fija, el primer requisito se montaba encima.
    local ayuda = "1-9 copia uno · C todos · rueda baja · los tienes en entrega/"
    local fuente = love.graphics.getFont()
    local _, lineasAyuda = fuente:getWrap(ayuda, w - 28)
    love.graphics.setColor(0.45, 0.55, 0.7)
    love.graphics.printf(ayuda, x + 14, y + 66, w - 28)

    -- La lista crece hasta pasarse del panel: se recorta a su zona y se mueve
    -- con la rueda. Sin esto, los últimos requisitos se pintan fuera de la
    -- pantalla y no hay forma de leerlos.
    local arriba = y + 72 + fuente:getHeight() * #lineasAyuda + 8
    local abajo = love.graphics.getHeight() - 56
    love.graphics.setScissor(x, arriba, w, abajo - arriba)
    local dy = arriba + 6 - pintar.scroll
    for i, r in ipairs(R.lista) do
      -- El número delante es la tecla que lo copia: trabajar es mandarle uno al
      -- agente, no la lista entera.
      love.graphics.setColor(0.45, 0.62, 0.95)
      love.graphics.printf(tostring(i), x + 14, dy, 16)
      love.graphics.setColor(1, 1, 1)
      local titulo = ("[%s] %s"):format(r.id, r.titulo)
      local _, lineasTit = fuente:getWrap(titulo, w - 46)
      love.graphics.printf(titulo, x + 32, dy, w - 46)
      dy = dy + fuente:getHeight() * #lineasTit + 4
      love.graphics.setColor(0.6, 0.66, 0.78)
      local _, lineas = fuente:getWrap(r.cuerpo, w - 46)
      love.graphics.printf(r.cuerpo, x + 32, dy, w - 46)
      dy = dy + fuente:getHeight() * #lineas + 16
    end
    love.graphics.setScissor()

    -- Cuánto se puede bajar: lo que mide la lista menos lo que cabe.
    pintar.maxScroll = math.max(0, (dy + pintar.scroll) - abajo)
    if pintar.scroll > pintar.maxScroll then pintar.scroll = pintar.maxScroll end

    if pintar.maxScroll > 0 then
      love.graphics.setColor(0.45, 0.5, 0.62)
      if pintar.scroll > 0 then love.graphics.printf("▲", x + w - 30, arriba - 2, 20) end
      if pintar.scroll < pintar.maxScroll then love.graphics.printf("▼", x + w - 30, abajo - 16, 20) end
    end
  end

  -- El aviso de copiado va en medio de la pantalla, no en una esquina del panel:
  -- si no se ve, la tecla parece rota aunque haya funcionado.
  if copiado then
    local W, H = love.graphics.getWidth(), love.graphics.getHeight()
    love.graphics.setColor(0.1, 0.35, 0.2, 0.92)
    love.graphics.rectangle("fill", W / 2 - 190, H / 2 - 26, 380, 52, 8)
    love.graphics.setColor(0.6, 0.95, 0.7)
    love.graphics.printf(
      copiado == "todos" and "todos los requisitos, copiados"
        or ("copiado: " .. tostring(copiado)),
      W / 2 - 180, H / 2 - 8, 360, "center")
  end
  if R.run then
    love.graphics.setColor(0.4, 0.45, 0.55)
    love.graphics.printf("vía " .. (R.via or "?"), x + 14, love.graphics.getHeight() - 34, w - 28)
  end
  if R.error then
    love.graphics.setColor(0.9, 0.6, 0.3)
    love.graphics.printf("sin red: " .. R.error, x + 14, love.graphics.getHeight() - 60, w - 28)
  end
  love.graphics.setColor(1, 1, 1)
end

return pintar
