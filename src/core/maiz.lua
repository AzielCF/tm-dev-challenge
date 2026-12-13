local maiz = {
  normal = {nombre="Clásico", intervalo=0.24, color={1,0.85,0.1}},
  explosivo = {nombre="Explosivo", intervalo=0.32, color={1,0.37,0.07}},
  misil = {nombre="Perseguidor", intervalo=0.28, color={0.3,1,0.86}},
  rapido = {nombre="Metralleta", intervalo=0.095, color={1,0.88,0.36}},
}

function maiz.tipo(bajas)
  if bajas >= 10 then return "rapido" end
  if bajas >= 6 then return "misil" end
  if bajas >= 3 then return "explosivo" end
  return "normal"
end

function maiz.mover(d, enemigos, dt)
  if d.tipo == "misil" then
    local distancia = math.huge
    for _, e in ipairs(enemigos) do
      local x,y = e.x+e.w/2-d.x, e.y+e.h/2-d.y
      local r = math.sqrt(x*x+y*y)
      if r > 0 and r < distancia then
        distancia = r
        d.vx,d.vy = 410*x/r,410*y/r
      end
    end
  end
  d.x,d.y = d.x+d.vx*dt,d.y+d.vy*dt
end

local function impacto(m,k)
  local e = m.enemigos[k]
  e.salud = (e.salud or 1)-1
  if e.salud > 0 then return end
  table.remove(m.enemigos,k)
  m.bajas,m.racha = m.bajas+1,m.racha+1
  m.record = math.max(m.record,m.bajas)
  m.arma = maiz.tipo(m.bajas)
  m.escala = 1+math.min(5,math.floor(m.racha/2))*0.1
end

function maiz.impactar(m,d,k)
  if d.tipo ~= "explosivo" then impacto(m,k); return end
  m.explosion = {x=d.x,y=d.y,t=0.18}
  for i=#m.enemigos,1,-1 do
    local e=m.enemigos[i]
    if i==k or (e.x+e.w/2-d.x)^2+(e.y+e.h/2-d.y)^2 <= 105^2 then impacto(m,i) end
  end
end

return maiz
