--[[
  El motor del juego: física, colisiones y estado. **Lua puro**.

  Aquí no se llama a `love.*` a propósito. Todo lo que decide qué pasa vive en
  este fichero, y por eso se puede probar sin abrir una ventana: `love . --test`
  corre los tests contra este módulo en medio segundo.

  Lo que pinta está en `pintar.lua`. Si te ves llamando a love.graphics desde
  aquí, casi seguro que la lógica se está mezclando con el dibujo.
]]

local mundos = require("src.core.mundos")
local partida = require("src.core.partida")
local motor = {}
motor.__index = motor

local GRAVEDAD = 1800      -- px/s²
local VELOCIDAD = 260      -- px/s en horizontal
local IMPULSO = 620        -- px/s al saltar

--- Un mundo nuevo, con su suelo y sus plataformas.
function motor.nuevo(ancho, alto, indice)
  local m = setmetatable({}, motor)
  m.nivel, m.record = indice or 1, 0
  local nivel = mundos.niveles[m.nivel]
  m.mundo = nivel.mundo
  m.ancho, m.alto = ancho or mundos.ancho, alto or mundos.alto
  m.jugador = { x = 80, y = 100, vx = 0, vy = 0, w = 28, h = 36, enSuelo = false }
  m.plataformas = {}
  for i, p in ipairs(nivel.plataformas) do
    m.plataformas[i] = { x = p.x, y = p.y + m.alto - mundos.alto,
      w = i == 1 and m.ancho or p.w, h = p.h, base=p.x, recorrido=p.recorrido }
  end
  m.inicio = { x = m.jugador.x, y = m.jugador.y }
  return m
end

function motor:siguienteNivel()
  local nuevo = motor.nuevo(self.ancho, self.alto, self.nivel % #mundos.niveles + 1)
  nuevo.record = self.record
  return nuevo
end

local function solapan(a, b)
  return a.x < b.x + b.w and b.x < a.x + a.w and a.y < b.y + b.h and b.y < a.y + a.h
end

--- Un paso de simulación. `entrada` es { izquierda, derecha, saltar }.
function motor:actualizar(dt, entrada)
  local j = self.jugador
  entrada = entrada or {}
  if self.estado and self.estado ~= "jugando" then return self end
  if self.huevo then partida.actualizar(self, dt, entrada); return self end

  self.fase = (self.fase or 0)+dt
  local arrastre = 0
  for _, p in ipairs(self.plataformas) do
    if p.recorrido then
      local x = p.base - p.recorrido*math.sin(self.fase*1.6)
      if j.enSuelo and j.y+j.h==p.y and j.x+j.w>p.x and j.x<p.x+p.w then
        arrastre = x-p.x
      elseif j.y<p.y+p.h and j.y+j.h>p.y then
        if j.x+j.w<=p.x then x=math.max(x,j.x+j.w)
        elseif j.x>=p.x+p.w then x=math.min(x,j.x-p.w) end
      end
      p.x = x
    end
  end
  j.vx = 0
  if entrada.izquierda then j.vx = -VELOCIDAD end
  if entrada.derecha then j.vx = j.vx + VELOCIDAD end
  if j.vx ~= 0 then j.izquierda = j.vx < 0 end
  if entrada.saltar and j.enSuelo then
    j.vy = -IMPULSO
    j.enSuelo = false
  end

  local gravedad = j.vy < 0 and GRAVEDAD or 2650
  j.vy = j.vy + gravedad * dt

  -- Se mueve un eje cada vez: así una colisión en X no se come la de Y, que es
  -- de donde salen los bugs de atravesar esquinas.
  local dx = j.vx*dt+arrastre
  j.x = j.x + dx
  for _, p in ipairs(self.plataformas) do
    if solapan(j, p) then
      if dx > 0 then j.x = p.x - j.w elseif dx < 0 then j.x = p.x + p.w end
    end
  end

  j.y = j.y + j.vy * dt
  j.enSuelo = false
  for _, p in ipairs(self.plataformas) do
    if solapan(j, p) then
      if j.vy > 0 then
        j.y = p.y - j.h
        j.vy = 0
        j.enSuelo = true
      elseif j.vy < 0 then
        j.y = p.y + p.h
        j.vy = 0
      end
    end
  end

  if j.y < 0 then j.y, j.vy = 0, 0 end
  if j.x < 0 then j.x = 0 end
  if j.x + j.w > self.ancho then j.x = self.ancho - j.w end

  -- Si se cae del mundo, vuelve a empezar.
  if j.y > self.alto + 200 then self:reiniciar() end
  if self.tramos then
    if self.meta then j.x=math.max(j.x,self.ancho-960) end
    self.camara = math.max(0,math.min(self.ancho-960,j.x-360))
    self.mundo = self.tramos[math.floor(j.x/960)+1]
    self.meta = self.meta or j.x >= self.ancho-560
    if not self.jefe then j.x=math.min(j.x,self.ancho-360) end
  end
  if self.estado then partida.actualizar(self, dt, entrada) end

  return self
end

function motor:pausar()
  if self.estado == "jugando" then self.estado = "pausa"
  elseif self.estado == "pausa" then self.estado = "jugando" end
end

function motor:jugar()
  self.plataformas,self.tramos,self.ancho = mundos.recorrido()
  self.camara,self.meta,self.fase,self.nivel = 0,false,0,1
  self.mundo=self.tramos[1]
  self.jugador.izquierda=false
  self:reiniciar()
  self.huevo = nil
  partida.iniciar(self)
end

function motor:reiniciar()
  local j = self.jugador
  j.x, j.y, j.vx, j.vy, j.enSuelo = self.inicio.x, self.inicio.y, 0, 0, false
end

return motor
