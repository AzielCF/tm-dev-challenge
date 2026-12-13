local partida = {}
local maiz = require("src.core.maiz")

function partida.iniciar(m)
  m.estado, m.vidas, m.bajas = "jugando", 3, 0
  m.tiempo, m.oleada, m.recarga, m.proteccion = 0, 0, 0, 0
  m.enemigos, m.disparos = {}, {}
  m.arma,m.racha,m.escala = "normal",0,1
  m.jefe,m.explosion,m.grupo,m.aviso = nil,nil,0,nil
end

local function toca(a, b)
  return a.x < b.x+b.w and b.x < a.x+a.w and a.y < b.y+b.h and b.y < a.y+a.h
end

local function morir(m)
  local j = m.jugador
  m.vidas = m.vidas - 1
  m.racha,m.escala = 0,1
  m.huevo = {x=j.x, y=j.y, vy=0, edad=0, origen=j.y}
end

local function renacer(m, dt)
  local h, j = m.huevo, m.jugador
  h.edad = h.edad + dt
  h.vy = h.vy + 1800 * dt
  local piso = m.plataformas[1].y
  for _, p in ipairs(m.plataformas) do
    if h.x+j.w > p.x and h.x < p.x+p.w and h.origen+j.h <= p.y then
      piso = math.min(piso, p.y)
    end
  end
  h.y = math.min(piso-j.h, h.y+h.vy*dt)
  if h.y == piso-j.h then
    h.rotura = (h.rotura or 0) + dt
    if h.rotura >= 0.55 then
      m.huevo = nil
      if m.vidas == 0 then m.estado = "derrota"; return end
      j.x, j.y, j.vx, j.vy, j.enSuelo = h.x, h.y, 0, 0, true
      m.proteccion = 1.5
    end
  end
end

function partida.actualizar(m, dt, entrada)
  if m.huevo then renacer(m, dt); return end
  local j = m.jugador
  m.tiempo = m.tiempo + dt
  m.proteccion = math.max(0, m.proteccion-dt)
  m.recarga = math.max(0, m.recarga-dt)
  if entrada.disparar and m.recarga == 0 then
    m.recarga = maiz[m.arma].intervalo
    table.insert(m.disparos, {tipo=m.arma,x=j.x+10, y=j.y+20, w=10, h=7, vy=0, vx=j.izquierda and -520 or 520})
  end
  if m.explosion then
    m.explosion.t = m.explosion.t-dt
    if m.explosion.t <= 0 then m.explosion=nil end
  end
  local centro=m.camara+480
  if m.tiempo < 60 and not m.aviso and (m.grupo+1)%5==0 and m.oleada-m.tiempo<=1 then
    m.aviso = j.x < centro and "izquierda" or "derecha"
  end
  if m.tiempo < 60 and m.tiempo >= m.oleada then
    local derecha = m.aviso=="derecha" or (not m.aviso and j.x < centro)
    local sorpresa = m.aviso ~= nil
    m.aviso=nil
    m.grupo = m.grupo+1
    local volador = not sorpresa and m.grupo%4 == 0
    local velocidad = volador and 160 or 110
    table.insert(m.enemigos, {x=m.camara+(derecha and 924 or 0), y=m.plataformas[1].y-26,
      w=36, h=26, vx=derecha and -velocidad or velocidad, volador=volador})
    m.oleada = m.tiempo + (m.tiempo < 20 and 2 or m.tiempo < 40 and 4 or 1.25)
  end
  if m.meta and m.tiempo >= 60 and not m.jefe then
    local izquierda = j.x>m.ancho-480
    m.jefe = {x=m.ancho-(izquierda and 950 or 108),y=m.plataformas[1].y-72,
      w=108,h=72,vx=izquierda and 140 or -140,salud=65}
    table.insert(m.enemigos,m.jefe)
  end
  for i = #m.disparos, 1, -1 do
    local d = m.disparos[i]
    maiz.mover(d,m.enemigos,dt)
    local quitar = d.x < m.camara-d.w or d.x > m.camara+960 or d.y < -d.h or d.y > m.alto
    for k, e in ipairs(m.enemigos) do
      if toca(d,e) then
        maiz.impactar(m,d,k)
        quitar = true
        break
      end
    end
    if quitar then table.remove(m.disparos,i) end
  end
  for i = #m.enemigos, 1, -1 do
    local e = m.enemigos[i]
    e.x = e.x + e.vx*dt
    if e.volador then e.y=m.plataformas[1].y-26-125*math.abs(math.sin(e.x/100)) end
    if e==m.jefe then
      if e.x <= m.ancho-960 then e.vx=140 elseif e.x+e.w >= m.ancho then e.vx=-140 end
    end
    if e~=m.jefe and (e.x < m.camara-e.w or e.x > m.camara+960) then
      table.remove(m.enemigos,i)
    elseif m.proteccion == 0 and toca(e,j) then
      if e~=m.jefe then table.remove(m.enemigos,i) end
      morir(m)
      return
    end
  end
  if m.jefe and m.jefe.salud<=0 and #m.enemigos == 0 then m.estado = "victoria" end
end

return partida
