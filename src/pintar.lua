-- Lo que se ve. Nada de lógica aquí: si una decisión del juego acaba en este
-- fichero, deja de poder probarse sin abrir una ventana.
local pintar = {}
local assets = require("src.core.assets")
local mundos = require("src.core.mundos")
local g = love.graphics
local maiz = require("src.core.maiz")
local tinta, ouro, creme = {0.12,0.09,0.22}, {1,0.81,0.16}, {1,0.97,0.82}

local function pollito(j, escala, m)
  local sprite = assets.pollito
  g.push()
  g.translate(math.floor(j.x) + (j.izquierda and j.w or 0), math.floor(j.y))
  escala = escala or 1
  g.translate((j.izquierda and 14 or -14)*(escala-1),-36*(escala-1))
  g.scale((j.izquierda and -2 or 2)*escala, 2*escala)
  local paso=0
  if m then
    paso = j.enSuelo and j.vx~=0 and math.sin(m.tiempo*22) or 0
    g.translate(7,18)
    g.rotate(j.enSuelo and paso*0.09 or j.vy*0.00024)
    g.translate(-7,-18-math.abs(paso)*1.3)
    if m.recarga>maiz[m.arma].intervalo*0.75 then g.translate(-1,0) end
    if not j.enSuelo then
      g.setColor(ouro)
      g.rectangle("fill",-3,6+math.sin(m.tiempo*28)*3,6,4)
    end
  end
  for y, fila in ipairs(sprite.pixeles) do
    for x = 1, #fila do
      local color = sprite.colores[fila:sub(x, x)]
      if color then
        g.setColor(color)
        local pie = y>15 and (x<7 and paso or -paso) or 0
        g.rectangle("fill", x-1+pie*2, y-1+math.min(0,pie), 1, 1)
      end
    end
  end
  g.pop()
end

local function combate(m)
  if m.escudo then
    g.setColor(0.4,1,1)
    g.circle("line",m.jugador.x+14,m.jugador.y+18,31)
  end
  for _, e in ipairs(m.enemigos or {}) do
    local s = e.w/12
    if e==m.jefe then
      g.setColor(ouro)
      g.rectangle("fill",e.x+31,e.y-5,46,11)
      for i=0,2 do g.rectangle("fill",e.x+31+i*19,e.y-14,8,10) end
      g.setColor(0.9,0.25,0.14)
      g.rectangle("fill",e.x+51,e.y-3,6,6)
    end
    for y, fila in ipairs(e.volador and assets.bicho or assets.cangrejo) do
      for x = 1, #fila do
        local c = fila:sub(x,x)
        if c ~= "." then
          if c ~= "r" then g.setColor(tinta)
          elseif e.volador then g.setColor(0.7,0.23,0.85)
          else g.setColor(0.94,0.15,0.13) end
          g.rectangle("fill", math.floor(e.x)+(x-1)*s, math.floor(e.y)+e.h-8*s+(y-1)*s, s, s)
        end
      end
    end
  end
  for _, d in ipairs(m.disparos or {}) do
    g.setColor(tinta)
    g.rectangle("fill",d.x-1,d.y-1,d.w+2,d.h+2)
    g.setColor(maiz[d.tipo].color)
    g.rectangle("fill",d.x,d.y,d.w,d.h,3)
  end
  g.setColor(ouro)
  if m.explosion then
    g.circle("line",m.explosion.x,m.explosion.y,105*(1-m.explosion.t/0.18))
  end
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
  elseif math.floor(m.proteccion*10)%2 == 0 then
    pollito(m.jugador,m.escala,m)
  end
end

function pintar.enBoton(px,py)
  local s,x,y = mundos.vista(g.getDimensions())
  return px >= x+380*s and px <= x+580*s and py >= y+250*s and py <= y+296*s
end

local function rotulo(texto, y, s, color)
  local inicio = 480-(#texto*6-1)*s/2
  for _, desplazamiento in ipairs({4,0}) do
    g.setColor(desplazamiento==0 and color or tinta)
    for i=1,#texto do
      for fila,bits in ipairs(assets.letras[texto:sub(i,i)]) do
        for col=0,4 do
          if math.floor(bits/2^(4-col))%2==1 then
            g.rectangle("fill",inicio+((i-1)*6+col)*s,y+(fila-1)*s+desplazamiento,s,s)
          end
        end
      end
    end
  end
end

local function menu(m)
  local gano = m.estado=="victoria"
  g.setColor(0.22,0.18,0.36)
  g.rectangle("fill",311,54,338,277,22)
  rotulo("PIOS",76,9,creme)
  rotulo("BATTLE",151,6,ouro)
  g.setColor(creme)
  local frase = gano and "¡Derrotaste al rey cangrejo!"
    or m.estado=="derrota" and "Sin vidas · Inténtalo otra vez" or "Llega a la bandera y vence al jefe"
  g.printf(frase,312,211,336,"center")
  g.setColor(0.87,0.36,0.12)
  g.rectangle("fill",380,256,200,46,8)
  g.setColor(ouro)
  g.rectangle("fill",380,250,200,46,8)
  g.setColor(tinta)
  g.printf("JUGAR",380,258,100,"center",0,2,2)
  g.setColor(creme)
  g.printf("Récord de bajas: " .. m.record,311,308,338,"center")
  pollito({x=114,y=464},3)
end

local function marcador(m)
  g.setColor(tinta)
  g.rectangle("fill",14,12,932,52,10)
  g.setColor(ouro)
  g.print(math.min(100,math.floor(m.jugador.x/(m.ancho-560)*100)).."% >",30,25,0,1.5,1.5)
  for i=1,3 do
    g.setColor(i<=m.vidas and creme or {0.34,0.29,0.45})
    g.ellipse("fill",132+i*23,37,8,11)
  end
  g.setColor(maiz[m.arma].color)
  g.print(maiz[m.arma].nombre,235,26,0,1.4,1.4)
  g.setColor(creme)
  g.print(("BAJAS  %02d      RÉCORD  %02d"):format(m.bajas,m.record),411,27,0,1.25,1.25)
  local jefe = m.jefe and m.jefe.salud>0
  g.print(jefe and "JEFE" or math.max(0,math.ceil(60-m.tiempo)).." s",708,26,0,1.4,1.4)
  g.setColor(0.35,0.31,0.46)
  g.rectangle("fill",780,32,144,10)
  g.setColor(jefe and {1,0.3,0.2} or ouro)
  g.rectangle("fill",780,32,144*(jefe and m.jefe.salud/65 or math.max(0,1-m.tiempo/60)),10)
  g.setColor(mundos[m.mundo].texto)
  g.printf(jefe and "¡Rey cangrejo!" or m.meta and "Resiste hasta que aparezca el jefe" or "Avanza hasta la bandera  >",0,76,960,"center")
end

local function paisaje(tema)
  g.setColor(tema.cielo)
  g.rectangle("fill", 0, 0, 960, 540)
  g.setColor(tema.astro)
  g.circle("fill", 764, 106, 48)
  if tema == mundos.noche then
    g.setColor(tema.cielo)
    g.circle("fill",782,90,43)
    g.setColor(creme)
    for i=1,55 do
      g.rectangle("fill",(i*197)%960,75+(i*i*13)%230,3,3)
    end
  end
  for i = 0, 3 do
    local x, y = 52 + i * 264, 100 + i % 2 * 62
    g.setColor(0.96, 1, 1, tema==mundos.noche and 0.16 or 1)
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
  if tema == mundos.noche then
    g.setColor(0.05,0.04,0.25,0.45)
    g.rectangle("fill",0,300,960,240)
  end
end

local function vista(m,w,h,offset)
  local escala, x, y = mundos.vista(w,h)
  x=x+offset
  if escala <= 0 then return end
  g.setScissor(x, y, 960 * escala, m.alto * escala)
  g.translate(x, y)
  g.scale(escala)
  local tema = mundos[m.mundo]
  paisaje(tema)
  g.push()
  g.translate(-math.floor(m.camara or 0),0)
  if m.tramos then
    g.setColor(tinta)
    g.rectangle("fill",m.ancho-560,354,6,146)
    g.setColor(ouro)
    g.polygon("fill",m.ancho-554,354,m.ancho-488,378,m.ancho-554,402)
  end
  for _, p in ipairs(m.plataformas) do
    if p.grano then
      local cx,cy=p.x+p.w/2,p.y-24+3*math.sin(m.tiempo*5)
      g.setColor(tinta)
      g.ellipse("fill",cx,cy,10,13)
      g.setColor(ouro)
      g.ellipse("fill",cx,cy,8,11)
      g.setColor(creme)
      g.rectangle("fill",cx-4,cy-7,4,6)
    end
    g.setColor(0.24, 0.16, 0.25)
    g.rectangle("fill", p.x, p.y, p.w, p.h)
    g.setColor(0.61, 0.33, 0.23)
    g.rectangle("fill", p.x + 2, p.y + 6, p.w - 4, p.h - 8)
    g.setColor(0.68, 0.92, 0.26)
    if p.recorrido then g.setColor(ouro) end
    g.rectangle("fill", p.x, p.y, p.w, 6)
    g.setColor(0.30, 0.62, 0.21)
    for px = p.x, p.x + p.w - 10, 16 do
      g.rectangle("fill", px, p.y + 6, 10, 4)
    end
  end

  if m.estado == "jugando" or m.estado == "pausa" then combate(m) end
  g.pop()
  if m.estado == "jugando" or m.estado == "pausa" then
    marcador(m)
    if m.estado == "pausa" then
      g.setColor(0.07,0.04,0.18,0.76)
      g.rectangle("fill",0,0,960,540)
      g.setColor(ouro)
      g.printf("PAUSA",0,214,320,"center",0,3,3)
      g.setColor(creme)
      g.printf("TAB para continuar   ·   El reloj del reto sigue activo",0,280,960,"center")
    end
  elseif m.estado then menu(m)
  else pollito(m.jugador) end

  g.setColor(creme)
  g.printf("A / D   Mover     ESPACIO   Saltar     X   Disparar     R   Reiniciar     TAB   Pausa     F1   Panel",0,516,960,"center")
  love.graphics.setColor(1, 1, 1)
end

function pintar.mundo(m,segundo)
  g.clear(0.07,0.08,0.11)
  local w,h=g.getDimensions()
  if segundo then
    for i,juego in ipairs({m,segundo}) do
      g.push("all")
      vista(juego,w/2-2,h,(i-1)*(w/2+2))
      g.pop()
    end
    g.setColor(creme)
    g.printf("J1   A / D   ·   Espacio   ·   X",0,14,w/2,"center")
    g.printf("J2   Flechas   ·   Arriba   ·   M",w/2,14,w/2,"center")
  else
    vista(m,w,h,0)
    if m.estado=="menu" then
      g.setColor(tinta)
      g.printf("P   ·   Dos jugadores",0,355,960,"center")
    end
  end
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
