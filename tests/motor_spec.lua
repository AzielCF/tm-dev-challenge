--[[
  Los casos de demo. Son de verdad y pasan: sirven para ver cómo se prueba esto
  y para que tengas una red desde el minuto uno.

  Añade los tuyos aquí mismo. Se corren con `love . --test`, sin instalar nada.
]]
return function (t)
  local motor = require("src.motor")

  t("el grano en altura absorbe un impacto y los rivales entran por la derecha", function (esperar)
    local m=motor.nuevo()
    m:jugar()
    local j,p=m.jugador,m.plataformas[2]
    j.x,j.y,j.enSuelo=p.x+p.w/2-14,p.y-j.h,true
    m:actualizar(1/60)
    esperar(m.escudo and not p.grano)
    esperar(m.enemigos[1].x>j.x and m.enemigos[1].vx<0)
    table.insert(m.enemigos,{x=j.x,y=j.y,w=35,h=24,vx=0})
    m:actualizar(1/60)
    esperar(not m.escudo and m.vidas==3)
  end)

  t("dos participantes tienen movimiento, cámara y disparos independientes", function (esperar)
    local a,b=motor.nuevo(),motor.nuevo()
    a:jugar()
    b:jugar()
    for _=1,100 do
      a:actualizar(1/60,{derecha=true})
      b:actualizar(1/60,{disparar=true})
    end
    esperar(a.camara>0 and b.camara==0)
    esperar(#a.disparos==0 and #b.disparos>0)
    esperar(a.jugador.x>b.jugador.x and a.enemigos~=b.enemigos)
  end)

  t("la plataforma transporta sin vibrar ni empujar contra obstáculos", function (esperar)
    local m=motor.nuevo()
    local p,j=m.plataformas[2],m.jugador
    j.x,j.y,j.enSuelo=p.x+15,p.y-j.h,true
    for _=1,300 do
      m:actualizar(1/60)
      esperar(math.abs(j.x-p.x-15)<0.001 and j.enSuelo and j.y+j.h==p.y)
    end
    table.insert(m.plataformas,{x=j.x-22,y=j.y,w=20,h=j.h})
    local limite=j.x-2
    for _=1,200 do m:actualizar(1/60); esperar(j.x>=limite) end
  end)

  t("la pausa congela el mundo y otro TAB lo reanuda", function (esperar)
    local m=motor.nuevo()
    m:jugar()
    m:actualizar(1/60)
    local x,t=m.enemigos[1].x,m.tiempo
    m:pausar()
    m:actualizar(1,{derecha=true,disparar=true})
    esperar(m.enemigos[1].x==x and m.tiempo==t and #m.disparos==0)
    m:pausar()
    m:actualizar(1/60)
    esperar(m.tiempo>t)
  end)

  t("el maíz cambia a las 3, 6 y 10 bajas y el daño corta la racha", function (esperar)
    local m = motor.nuevo()
    local maiz = require("src.core.maiz")
    m:jugar()
    for i=1,10 do
      m.enemigos={{}}
      maiz.impactar(m,{tipo="normal"},1)
      esperar(m.arma == (i<3 and "normal" or i<6 and "explosivo" or i<10 and "misil" or "rapido"))
    end
    esperar(m.escala == 1.5)
    m.enemigos={{x=80,y=100,w=30,h=24,vx=0}}
    m:actualizar(1/60)
    esperar(m.escala==1 and m.racha==0 and m.arma=="rapido")
  end)

  t("explosión limitada al radio y misil hacia el objetivo cercano", function (esperar)
    local maiz = require("src.core.maiz")
    local m = motor.nuevo()
    m:jugar()
    for _, x in ipairs({0,60,200}) do table.insert(m.enemigos,{x=x,y=0,w=10,h=10}) end
    maiz.impactar(m,{tipo="explosivo",x=0,y=0},1)
    esperar(#m.enemigos==1 and m.bajas==2)
    local d={tipo="misil",x=300,y=100,vx=500,vy=0}
    maiz.mover(d,m.enemigos,1/60)
    esperar(d.x<300 and d.y<100)
  end)

  t("el recorrido completo permite ganar a 30 y 60 Hz", function (esperar)
    for _,hz in ipairs({30,60}) do
      local m = motor.nuevo()
      m:jugar()
      local noche=false
      for _=1,90*hz do
        local j,e=m.jugador,m.jefe
        local saltar=false
        for _,p in ipairs(m.plataformas) do
          if p.h==70 and p.x>j.x and p.x-j.x<112 then saltar=true end
        end
        m:actualizar(1/hz,{
          derecha=not m.meta or (e and e.x>j.x and j.izquierda),
          izquierda=m.meta and e and e.x<j.x and not j.izquierda,
          saltar=saltar,disparar=true,
        })
        noche=noche or m.mundo=="noche"
        if m.estado~="jugando" then break end
      end
      esperar(noche and m.meta and m.camara==m.ancho-960)
      esperar(m.estado=="victoria" and m.jefe.salud==0 and m.tiempo>=60)
    end
  end)

  t("el menú espera y sobrevivir sin avanzar no basta", function (esperar)
    local m = motor.nuevo()
    m.estado = "menu"
    m:actualizar(1/60, {derecha=true})
    esperar(m.jugador.x == m.inicio.x)
    m:jugar()
    for _ = 1, 70*60 do
      m:actualizar(1/60, {disparar=true})
    end
    esperar(m.estado == "jugando" and not m.jefe and m.bajas > 20 and m.vidas == 3)
    esperar(m.tiempo >= 60 and #m.enemigos == 0)
  end)

  t("el récord se conserva al reiniciar y cambiar de mapa", function (esperar)
    local m = motor.nuevo()
    m:jugar()
    for _ = 1, 360 do m:actualizar(1/60, {disparar=true}) end
    local mejor = m.bajas
    esperar(mejor > 1 and m.record == mejor)
    m:jugar()
    esperar(m.bajas == 0 and m.record == mejor)
    m = m:siguienteNivel()
    m:jugar()
    for _ = 1, 120 do m:actualizar(1/60, {disparar=true}) end
    esperar(m.bajas == 1 and m.record == mejor)
  end)

  t("tres impactos terminan la partida y jugar restaura las vidas", function (esperar)
    local m = motor.nuevo()
    m:jugar()
    for _ = 1, 40*30 do m:actualizar(1/30) end
    esperar(m.estado == "derrota" and m.vidas == 0)
    m:jugar()
    esperar(m.vidas == 3 and m.tiempo == 0 and #m.enemigos == 0)
  end)

  t("el huevo cae y el pollito reaparece protegido en la misma columna", function (esperar)
    local m = motor.nuevo()
    m:jugar()
    m.enemigos = {{x=80,y=100,w=32,h=24,vx=0}}
    m:actualizar(1/60)
    esperar(m.huevo and m.vidas == 2)
    for _ = 1, 10 do m:actualizar(1/60) end
    esperar(m.huevo.y > 100)
    for _ = 1, 60 do m:actualizar(1/60) end
    esperar(not m.huevo and m.jugador.x == 80 and m.jugador.y == 464 and m.proteccion > 0)
  end)

  t("el jugador cae con la gravedad", function (esperar)
    local m = motor.nuevo()
    local y0 = m.jugador.y
    m:actualizar(0.1, {})
    esperar(m.jugador.y > y0, "debería haber bajado")
  end)

  t("el salto responde de inmediato y cae más rápido de lo que sube", function (esperar)
    for _, hz in ipairs({30, 60}) do
      local m = motor.nuevo()
      for _ = 1, hz do m:actualizar(1/hz) end
      local j, subida, bajada = m.jugador, 0, 0
      local y = j.y
      m:actualizar(1/hz, {saltar=true})
      esperar(j.y < y)
      for _ = 1, hz do
        if j.enSuelo then break end
        if j.vy < 0 then subida = subida + 1 else bajada = bajada + 1 end
        m:actualizar(1/hz)
      end
      esperar(j.enSuelo and bajada < subida)
    end
  end)

  t("el suelo lo para", function (esperar)
    local m = motor.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    esperar(m.jugador.enSuelo, "tendría que estar en el suelo")
    esperar(m.jugador.y + m.jugador.h <= m.alto - 40 + 0.5, "no atraviesa el suelo")
  end)

  t("solo salta si está apoyado", function (esperar)
    local m = motor.nuevo()
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy < 0, "el salto le da impulso hacia arriba")
    local vy = m.jugador.vy
    m:actualizar(1 / 60, { saltar = true })
    esperar(m.jugador.vy > vy, "en el aire, saltar otra vez no hace nada")
  end)

  t("no se sale por los lados", function (esperar)
    local m = motor.nuevo()
    for _ = 1, 600 do m:actualizar(1 / 60, { izquierda = true }) end
    esperar(m.jugador.x >= 0, "se quedó dentro por la izquierda")
  end)

  t("caerse del mundo devuelve al inicio", function (esperar)
    local m = motor.nuevo()
    m.jugador.y = m.alto + 400
    m:actualizar(1 / 60, {})
    esperar(m.jugador.y == m.inicio.y, "vuelve donde empezó")
  end)

  -- Apoyado encima de la plataforma `p`, no solo a su altura.
  local function sobre(m, p)
    local j = m.jugador
    return j.enSuelo and j.y + j.h == p.y and j.x + j.w > p.x and j.x < p.x + p.w
  end

  t("las dos direcciones simultáneas se anulan", function (esperar)
    local m = motor.nuevo()
    local x = m.jugador.x
    m:actualizar(1 / 60, { izquierda = true, derecha = true })
    esperar(m.jugador.x == x and m.jugador.vx == 0, "se movió con ambas flechas")
  end)

  t("la vista centra el mundo completo sin deformarlo", function (esperar)
    local vista = require("src.core.mundos").vista
    local escala, x, y = vista(1280, 540)
    esperar(escala == 1 and x == 160 and y == 0, "ventana ancha")
    escala, x, y = vista(480, 540)
    esperar(escala == 0.5 and x == 0 and y == 135, "ventana alta")
  end)

  for _, hz in ipairs({ 30, 60 }) do
    local dt = 1 / hz
    t("límites superior y derecho a " .. hz .. " Hz", function (esperar)
      local m = motor.nuevo()
      local j = m.jugador
      j.x, j.y, j.vy = m.ancho - j.w - 1, 1, -400
      m:actualizar(dt, { derecha = true })
      esperar(j.x + j.w == m.ancho, "sale por la derecha")
      esperar(j.y == 0 and j.vy == 0, "atraviesa el techo")
      for _ = 1, hz do m:actualizar(dt, { derecha = true }) end
      esperar(sobre(m, m.plataformas[1]), "falta suelo en el extremo derecho")
    end)

    t("las plataformas son sólidas por los cuatro lados a " .. hz .. " Hz", function (esperar)
      local m = motor.nuevo()
      local j = m.jugador
      for i = 2, 3 do
        local p = m.plataformas[i]
        j.x, j.y, j.vy = p.x - j.w - 1, p.y, 0
        m:actualizar(dt, { derecha = true })
        esperar(j.x + j.w == p.x, "entra por la izquierda")
        j.x, j.y, j.vy = p.x + p.w + 1, p.y, 0
        m:actualizar(dt, { izquierda = true })
        esperar(j.x == p.x + p.w, "entra por la derecha")
        j.x, j.y, j.vy = p.x + 10, p.y + p.h + 1, -400
        m:actualizar(dt, {})
        esperar(j.y == p.y + p.h and j.vy == 0, "atraviesa la base")
        j.y, j.vy = p.y - j.h - 1, 400
        m:actualizar(dt, {})
        esperar(sobre(m, p), "falló el aterrizaje")
      end
    end)
  end

  t("tres niveles distintos vuelven al primero sin compartir estado", function (esperar)
    local m = motor.nuevo()
    m.plataformas[2].x = -1
    for _, i in ipairs({2, 3, 1}) do
      m = m:siguienteNivel()
      esperar(m.nivel == i and #m.plataformas == i + 2, "nivel incorrecto")
      esperar(m.plataformas[2].x > 0, "datos modificados")
      esperar(m.jugador.x == m.inicio.x, "posición inicial")
    end
  end)

  t("cada salto entre plataformas se puede completar", function (esperar)
    for i = 1, 3 do
      local m = motor.nuevo(nil, nil, i)
      for k = 2, #m.plataformas do
        local j, origen, meta = m.jugador, m.plataformas[k - 1], m.plataformas[k]
        j.x = k == 2 and m.inicio.x or origen.x + origen.w - j.w
        j.y, j.vy, j.enSuelo = origen.y - j.h, 0, true
        for paso = 1, 90 do
          m:actualizar(1 / 60, {derecha = j.x < meta.x + 12, saltar = paso == 1})
          if sobre(m, meta) then break end
        end
        esperar(sobre(m, meta), "nivel " .. i .. ", plataforma " .. k)
      end
    end
  end)

  t("desde el suelo se sube a la primera plataforma", function (esperar)
    local m = motor.nuevo()
    local p1 = m.plataformas[2]
    for _ = 1, 200 do m:actualizar(1 / 60, {}) end
    local llego = false
    for _ = 1, 600 do
      m:actualizar(1 / 60, { derecha = true, saltar = true })
      if sobre(m, p1) then llego = true; break end
    end
    esperar(llego, "saltando hacia la derecha tendría que acabar encima")
  end)

  t("desde la primera plataforma se sube a la segunda", function (esperar)
    local m = motor.nuevo()
    local p1, p2 = m.plataformas[2], m.plataformas[3]
    local j = m.jugador
    -- Colocado en el borde derecho de la primera, ya apoyado.
    j.x, j.y, j.vy = p1.x + p1.w - j.w, p1.y - j.h, 0
    m:actualizar(1 / 60, {})
    esperar(sobre(m, p1), "empieza apoyado en la primera")
    local llego = false
    m:actualizar(1 / 60, { derecha = true, saltar = true })
    for _ = 1, 120 do
      m:actualizar(1 / 60, { derecha = true })
      if sobre(m, p2) then llego = true; break end
    end
    esperar(llego, "un salto hacia la derecha tendría que dejarlo encima")
  end)
end
