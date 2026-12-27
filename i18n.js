/* To Run RP10s – idiomas da área do atleta (pt-BR, es, en).
   Como funciona: o app é escrito em português. Este arquivo traduz na tela, depois que ela é desenhada,
   os textos do próprio app (botões, rótulos, tipos de treino, blocos). Textos digitados pelo treinador
   (nome do treino, observações, exercícios) NÃO são traduzidos. Nada é gravado no banco: os valores
   continuam em português. O idioma fica no aparelho (localStorage). */
(function(){
"use strict";
var KEY="torun_lang",LANGS=[["pt","Português"],["es","Español"],["en","English"]];
var lang=(function(){
  try{var s=localStorage.getItem(KEY);if(s&&/^(pt|es|en)$/.test(s))return s}catch(e){}
  var n=((navigator.languages&&navigator.languages[0])||navigator.language||"pt").toLowerCase();
  return n.indexOf("es")===0?"es":n.indexOf("en")===0?"en":"pt";
})();
var LOC={pt:"pt-BR",es:"es-419",en:"en-US"};

/* ---------- dicionário: [pt, es, en] ---------- */
var D=[
/* login e cadastro */
["Área do atleta","Área del atleta","Athlete area"],
["E-mail","Correo electrónico","Email"],["Senha","Contraseña","Password"],["Nova senha","Nueva contraseña","New password"],
["Entrar","Entrar","Sign in"],["Criar conta","Crear cuenta","Create account"],["Esqueci a senha","Olvidé mi contraseña","Forgot password"],
["Enviar link","Enviar enlace","Send link"],["Salvar nova senha","Guardar nueva contraseña","Save new password"],
["Voltar para o login","Volver al inicio de sesión","Back to sign in"],
["O que você quer?","¿Qué quieres?","What do you want?"],
["Consultoria de treino","Asesoría de entrenamiento","Training coaching"],
["Só avaliação da corrida","Solo evaluación de la carrera","Running analysis only"],
["Nome completo","Nombre completo","Full name"],
["Suas melhores marcas","Tus mejores marcas","Your personal bests"],
["Preencha pelo menos uma. Elas servem para calcular os ritmos dos seus treinos.","Completa al menos una. Sirven para calcular los ritmos de tus entrenamientos.","Fill in at least one. They are used to calculate the paces of your workouts."],
["Meia maratona (21 km)","Media maratón (21 km)","Half marathon (21 km)"],["Maratona (42 km)","Maratón (42 km)","Marathon (42 km)"],
["Meia maratona","Media maratón","Half marathon"],["Maratona","Maratón","Marathon"],
["Ainda não tenho marca","Todavía no tengo marca","I don't have a time yet"],["Este convite venceu. Preencha o cadastro normalmente.","Esta invitación venció. Completa el registro normalmente.","This invite has expired. Please fill in the sign-up as usual."],
["Dias que você pode treinar","Días en que puedes entrenar","Days you can train"],
["Marque todos os dias da semana em que você consegue correr. Os treinos serão montados só nesses dias.","Marca todos los días de la semana en que puedes correr. Los entrenamientos se armarán solo en esos días.","Select every day of the week you can run. Workouts will be planned only on those days."],
["seg","seg","sec"],["Seg","Lun","Mon"],["Ter","Mar","Tue"],["Qua","Mié","Wed"],["Qui","Jue","Thu"],["Sex","Vie","Fri"],["Sáb","Sáb","Sat"],["Dom","Dom","Sun"],
["Segunda","Lunes","Monday"],["Terça","Martes","Tuesday"],["Quarta","Miércoles","Wednesday"],["Quinta","Jueves","Thursday"],["Sexta","Viernes","Friday"],["Sábado","Sábado","Saturday"],["Domingo","Domingo","Sunday"],
["Coloque seu nome.","Escribe tu nombre.","Enter your name."],
["Preencha pelo menos uma das suas melhores marcas.","Completa al menos una de tus mejores marcas.","Fill in at least one of your personal bests."],
["Marque pelo menos um dia da semana em que você pode treinar.","Marca al menos un día de la semana en que puedes entrenar.","Select at least one day of the week you can train."],
["Conta criada! Confira seu e-mail (e a caixa de spam) para confirmar o cadastro e depois entre.","¡Cuenta creada! Revisa tu correo (y la carpeta de spam) para confirmar el registro y luego ingresa.","Account created! Check your email (and spam folder) to confirm your registration, then sign in."],
["Pronto! Enviamos um link para o seu e-mail.","¡Listo! Te enviamos un enlace por correo.","Done! We sent a link to your email."],
["E-mail ou senha incorretos.","Correo o contraseña incorrectos.","Incorrect email or password."],
["Confirme seu e-mail antes de entrar (veja sua caixa de entrada).","Confirma tu correo antes de entrar (revisa tu bandeja de entrada).","Confirm your email before signing in (check your inbox)."],
["Este e-mail já tem cadastro. Use \"Entrar\".","Este correo ya está registrado. Usa \"Entrar\".","This email is already registered. Use \"Sign in\"."],
["Muitas tentativas. Aguarde alguns minutos.","Demasiados intentos. Espera unos minutos.","Too many attempts. Please wait a few minutes."],
["Já fui liberado","Ya fui habilitado","I've been approved"],["Avisar no WhatsApp","Avisar por WhatsApp","Message on WhatsApp"],
["Sair","Salir","Sign out"],["Atualizar","Actualizar","Refresh"],
/* navegação */
["Hoje","Hoy","Today"],["Semana","Semana","Week"],["Provas","Carreras","Races"],["Evolução","Evolución","Progress"],["Materiais","Materiales","Materials"],
["Carregando…","Cargando…","Loading…"],["Carregando treino…","Cargando entrenamiento…","Loading workout…"],
["Sua semana","Tu semana","Your week"],["Suas provas","Tus carreras","Your races"],["Calendário anual e metas","Calendario anual y metas","Yearly calendar and goals"],
["Sua evolução","Tu evolución","Your progress"],["E-books, guias e calculadoras","E-books, guías y calculadoras","E-books, guides and calculators"],
["Treino de hoje","Entrenamiento de hoy","Today's workout"],["Amanhã","Mañana","Tomorrow"],
["Nenhum treino para hoje. Dia de descanso ou o treino ainda vai ser publicado.","No hay entrenamiento para hoy. Día de descanso o el entrenamiento aún no fue publicado.","No workout for today. Rest day, or the workout hasn't been published yet."],
/* treino */
["Rodagem","Rodaje","Easy run"],["Longão","Fondo largo","Long run"],["Tiros","Series","Intervals"],["Progressivos","Progresivos","Progressive runs"],
["Aceleração","Aceleración","Strides"],["Intervalado","Intervalado","Interval training"],["Fartlek","Fartlek","Fartlek"],["Morro","Cuestas","Hills"],
["Circuito","Circuito","Circuit"],["Tempo run","Tempo run","Tempo run"],["Regenerativo","Regenerativo","Recovery run"],["Fortalecimento","Fortalecimiento","Strength"],
["Educativos","Ejercicios técnicos","Running drills"],["Prova","Carrera","Race"],["Teste","Prueba","Time trial"],["Descanso","Descanso","Rest"],["Outro","Otro","Other"],
["Regenerativo + Tiros","Regenerativo + Series","Recovery run + Intervals"],
["Feito","Hecho","Done"],["Não feito","No hecho","Not done"],["Sem registro","Sin registro","Not logged"],["Pendente","Pendiente","Pending"],
["Aquecimento","Calentamiento","Warm-up"],["Principal","Principal","Main set"],["Desaquecimento","Enfriamiento","Cool-down"],["Força","Fuerza","Strength"],
["Alongamento","Estiramiento","Stretching"],["HIIT / Circuito","HIIT / Circuito","HIIT / Circuit"],
["Registro do atleta","Registro del atleta","Athlete log"],["Não realizado","No realizado","Not completed"],
["Registrar treino","Registrar entrenamiento","Log workout"],["Editar registro","Editar registro","Edit log"],["Editar","Editar","Edit"],["Apagar","Borrar","Delete"],
["Muito bem","Muy bien","Great"],["Bem","Bien","Good"],["Normal","Normal","Okay"],["Cansado","Cansado","Tired"],["Com dor","Con dolor","In pain"],
/* registrar treino */
["Fez o treino?","¿Hiciste el entrenamiento?","Did you do the workout?"],["Sim, fiz","Sí, lo hice","Yes, I did"],["Não consegui","No pude","I couldn't"],
["Distância (km)","Distancia (km)","Distance (km)"],["Tempo (min)","Tiempo (min)","Time (min)"],
["Esforço (PSE de 0 a 10)","Esfuerzo (PSE de 0 a 10)","Effort (RPE 0 to 10)"],["0 = repouso · 5 = forte · 10 = máximo","0 = reposo · 5 = fuerte · 10 = máximo","0 = rest · 5 = hard · 10 = maximum"],
["Resultado do teste","Resultado de la prueba","Test result"],
["Os ritmos dos próximos treinos passam a ser calculados por este teste.","Los ritmos de los próximos entrenamientos se calcularán con esta prueba.","The paces of your next workouts will be calculated from this test."],
["Tempo","Tiempo","Time"],
["Cumpriu o treino como foi passado?","¿Cumpliste el entrenamiento como se indicó?","Did you complete the workout as prescribed?"],
["Sim, 100%","Sí, 100%","Yes, 100%"],["Parte do treino","Parte del entrenamiento","Part of the workout"],["Adaptei / mudei","Lo adapté / cambié","I adapted / changed it"],
["Como você se sentiu?","¿Cómo te sentiste?","How did you feel?"],
["Como está seu corpo","Cómo está tu cuerpo","How is your body"],
["Ajuda o treinador a ajustar a carga e evitar excesso de treino.","Ayuda al entrenador a ajustar la carga y evitar el exceso de entrenamiento.","Helps your coach adjust the load and avoid overtraining."],
["Qualidade do sono","Calidad del sueño","Sleep quality"],["Energia / disposição","Energía / ánimo","Energy / mood"],["Dor muscular","Dolor muscular","Muscle soreness"],
["Estresse (trabalho, estudo, vida)","Estrés (trabajo, estudio, vida)","Stress (work, study, life)"],["Alimentação do dia","Alimentación del día","Nutrition of the day"],
["Péssima","Pésima","Terrible"],["Ruim","Mala","Poor"],["Regular","Regular","Fair"],["Boa","Buena","Good"],["Ótima","Excelente","Excellent"],
["Muito baixa","Muy baja","Very low"],["Baixa","Baja","Low"],["Nenhuma","Ninguno","None"],["Leve","Leve","Mild"],["Moderada","Moderado","Moderate"],["Forte","Fuerte","Strong"],["Muito forte","Muy fuerte","Very strong"],
["Nenhum","Ninguno","None"],["Baixo","Bajo","Low"],["Médio","Medio","Medium"],["Alto","Alto","High"],["Muito alto","Muy alto","Very high"],
["Onde está a dor?","¿Dónde está el dolor?","Where does it hurt?"],["Horas de sono","Horas de sueño","Hours of sleep"],["FC ao acordar","FC al despertar","Resting HR on waking"],["Água (litros)","Agua (litros)","Water (liters)"],
["FC ao acordar: medida deitado, antes de levantar (relógio ou 1 min no pulso). Opcional.","FC al despertar: medida acostado, antes de levantarte (reloj o 1 min en la muñeca). Opcional.","Resting HR on waking: measured lying down, before getting up (watch or 1 min at the wrist). Optional."],
["Comentário para o treinador","Comentario para el entrenador","Comment for your coach"],
["Salvar","Guardar","Save"],["Cancelar","Cancelar","Cancel"],["Fechar","Cerrar","Close"],["Confirmar","Confirmar","Confirm"],["Agora não","Ahora no","Not now"],
["Ex.: panturrilha direita","Ej.: pantorrilla derecha","E.g.: right calf"],["Ex.: 7","Ej.: 7","E.g.: 7"],["Ex.: 2,5","Ej.: 2,5","E.g.: 2.5"],
["Ex.: senti a panturrilha no final","Ej.: sentí la pantorrilla al final","E.g.: felt my calf at the end"],
["Escolha o esforço (PSE).","Elige el esfuerzo (PSE).","Choose your effort (RPE)."],
["Horas de sono: use um número entre 0 e 16.","Horas de sueño: usa un número entre 0 y 16.","Hours of sleep: use a number between 0 and 16."],
["FC ao acordar: use um valor entre 25 e 140 bpm.","FC al despertar: usa un valor entre 25 y 140 lpm.","Resting HR: use a value between 25 and 140 bpm."],
["Coloque a distância do teste.","Escribe la distancia de la prueba.","Enter the test distance."],
/* semana */
["Volume da semana","Volumen de la semana","Weekly volume"],["Semana anterior","Semana anterior","Previous week"],["Próxima semana","Próxima semana","Next week"],
["Seu volume está abaixo dessa referência","Tu volumen está por debajo de esta referencia","Your volume is below this reference"],["de propósito","a propósito","on purpose"],
["fratura por estresse","fractura por estrés","stress fracture"],
["Referências para corredores experientes; cada atleta tem seu tempo de adaptação.","Referencias para corredores con experiencia; cada atleta tiene su tiempo de adaptación.","References for experienced runners; each athlete adapts at their own pace."],
/* provas */
["Próxima prova","Próxima carrera","Next race"],["Próximo objetivo principal","Próximo objetivo principal","Next main goal"],["Meta:","Meta:","Goal:"],
["A = objetivo principal · B = prova importante · C = preparatória / treino","A = objetivo principal · B = carrera importante · C = preparatoria / entrenamiento","A = main goal · B = important race · C = preparation / training"],
["+ Adicionar prova","+ Agregar carrera","+ Add race"],["Adicionar prova","Agregar carrera","Add race"],
["Registrar resultado da prova","Registrar resultado de la carrera","Log race result"],["Hoje é dia de prova!","¡Hoy es día de carrera!","Race day is today!"],
["Boa prova! Quando terminar, registre seu resultado aqui.","¡Buena carrera! Cuando termines, registra tu resultado aquí.","Good luck! When you finish, log your result here."],
["Como foi a prova?","¿Cómo fue la carrera?","How was the race?"],
["Nome da prova","Nombre de la carrera","Race name"],["Data","Fecha","Date"],["Cidade / local","Ciudad / lugar","City / location"],["Distância","Distancia","Distance"],
["Outra","Otra","Other"],["Prioridade","Prioridad","Priority"],["Meta de tempo","Meta de tiempo","Target time"],["(opcional)","(opcional)","(optional)"],
["Meta / objetivo","Meta / objetivo","Goal / objective"],["Observações","Observaciones","Notes"],
["A · Objetivo principal","A · Objetivo principal","A · Main goal"],["B · Prova importante","B · Carrera importante","B · Important race"],["C · Preparatória / treino","C · Preparatoria / entrenamiento","C · Preparation / training"],
["Objetivo principal","Objetivo principal","Main goal"],["Prova importante","Carrera importante","Important race"],["Preparatória / treino","Preparatoria / entrenamiento","Preparation / training"],
["Resultado","Resultado","Result"],["Tempo oficial","Tiempo oficial","Official time"],["Colocação","Posición","Placement"],
["Salvar também nas provas e melhores marcas","Guardar también en carreras y mejores marcas","Also save to races and personal bests"],
["Registrar prova ou teste","Registrar carrera o prueba","Log race or test"],
["é hoje!","¡es hoy!","it's today!"],["é amanhã","es mañana","it's tomorrow"],
["Ex.: Corrida de São Silvestre","Ej.: Maratón de Santiago","E.g.: City 10K"],["Ex.: Brusque","Ej.: Lima","E.g.: Boston"],
["Ex.: baixar de 20 min · pódio na categoria · completar bem","Ej.: bajar de 20 min · podio en la categoría · terminar bien","E.g.: break 20 min · podium in my category · finish strong"],
["Ex.: percurso com subida, largada às 7h","Ej.: recorrido con subida, largada a las 7 h","E.g.: hilly course, 7 am start"],
["Ano anterior","Año anterior","Previous year"],["Próximo ano","Próximo año","Next year"],
["Janeiro","Enero","January"],["Fevereiro","Febrero","February"],["Março","Marzo","March"],["Abril","Abril","April"],["Maio","Mayo","May"],["Junho","Junio","June"],
["Julho","Julio","July"],["Agosto","Agosto","August"],["Setembro","Septiembre","September"],["Outubro","Octubre","October"],["Novembro","Noviembre","November"],["Dezembro","Diciembre","December"],
/* evolução */
["Risco de overtraining","Riesgo de sobreentrenamiento","Overtraining risk"],
["Verde — pode seguir o plano","Verde — puedes seguir el plan","Green — keep following the plan"],
["Amarelo — atenção, avalie reduzir a carga","Amarillo — atención, evalúa reducir la carga","Yellow — caution, consider reducing the load"],
["Vermelho — risco de overtraining, reduza a carga","Rojo — riesgo de sobreentrenamiento, reduce la carga","Red — overtraining risk, reduce the load"],
["Carga 7 dias (PSE × min)","Carga 7 días (PSE × min)","7-day load (RPE × min)"],["Semana ÷ média do mês","Semana ÷ promedio del mes","Week ÷ monthly average"],
["Monotonia","Monotonía","Monotony"],["Bem-estar (0–100)","Bienestar (0–100)","Well-being (0–100)"],["Sono (média, h)","Sueño (promedio, h)","Sleep (avg, h)"],
["FC repouso vs normal","FC en reposo vs normal","Resting HR vs normal"],
["Nenhum sinal de alerta nos últimos 7 dias.","Ninguna señal de alerta en los últimos 7 días.","No warning signs in the last 7 days."],
["Ainda não há registros nos últimos 7 dias.","Aún no hay registros en los últimos 7 días.","No logs in the last 7 days yet."],
["Semana ÷ mês: ideal entre 0,8 e 1,3. Monotonia acima de 2 indica pouca variação entre dias fortes e leves.","Semana ÷ mes: ideal entre 0,8 y 1,3. Monotonía por encima de 2 indica poca variación entre días fuertes y suaves.","Week ÷ month: ideal between 0.8 and 1.3. Monotony above 2 means little variation between hard and easy days."],
["Avaliação da corrida","Evaluación de la carrera","Running analysis"],
["Envie um vídeo correndo. O treinador analisa sua técnica e devolve o relatório.","Envía un video corriendo. El entrenador analiza tu técnica y te devuelve el informe.","Send a video of you running. Your coach analyzes your technique and sends back the report."],
["Nenhuma avaliação ainda.","Aún no hay evaluaciones.","No analyses yet."],["Nova avaliação","Nueva evaluación","New analysis"],
["Últimos 30 dias","Últimos 30 días","Last 30 days"],["Quilômetros","Kilómetros","Kilometers"],["Treinos cumpridos","Entrenamientos cumplidos","Workouts completed"],
["Esforço médio","Esfuerzo promedio","Average effort"],["Volume de corrida","Volumen de carrera","Running volume"],["Planejado × feito, em km","Planificado × hecho, en km","Planned × done, in km"],
["Planejado","Planificado","Planned"],["Blocos de 4 semanas","Bloques de 4 semanas","4-week blocks"],["Km por semana","Km por semana","Km per week"],["Carga por semana","Carga por semana","Load per week"],
["Carga = esforço (PSE) × minutos de treino","Carga = esfuerzo (PSE) × minutos de entrenamiento","Load = effort (RPE) × training minutes"],
["Recordes e provas","Récords y carreras","Records and races"],["Prova","Carrera","Race"],["Ritmo","Ritmo","Pace"],
["+ Registrar prova ou teste","+ Registrar carrera o prueba","+ Log race or test"],["Todas as provas","Todas las carreras","All races"],
["Melhor marca","Mejor marca","Personal best"],["Ritmos de treino","Ritmos de entrenamiento","Training paces"],
["Calculados a partir da melhor marca. 100% = ritmo da prova; abaixo de 100% = mais lento; acima = mais rápido.","Calculados a partir de la mejor marca. 100% = ritmo de carrera; por debajo de 100% = más lento; por encima = más rápido.","Calculated from your personal best. 100% = race pace; below 100% = slower; above = faster."],
["Referência","Referencia","Reference"],["Ritmo/km","Ritmo/km","Pace/km"],["Suas melhores marcas","Tus mejores marcas","Your personal bests"],
/* mensalidade / conta */
["Meu cadastro","Mi registro","My profile"],["Editar cadastro","Editar registro","Edit profile"],["Plano:","Plan:","Plan:"],["Próximo vencimento:","Próximo vencimiento:","Next due date:"],
["Últimos pagamentos","Últimos pagos","Recent payments"],["Enviar comprovante","Enviar comprobante","Send payment receipt"],["Já paguei · enviar comprovante","Ya pagué · enviar comprobante","I've paid · send receipt"],
["Em conferência","En revisión","Under review"],["Confirmado","Confirmado","Confirmed"],["Recusado","Rechazado","Declined"],
["Comprovante enviado!","¡Comprobante enviado!","Receipt sent!"],["Enviando comprovante…","Enviando comprobante…","Sending receipt…"],["Aguarde","Espera","Please wait"],
["Não foi possível enviar","No se pudo enviar","Could not send"],["Acesso pausado","Acceso pausado","Access paused"],
["Complete seu cadastro","Completa tu registro","Complete your profile"],["Completar agora","Completar ahora","Complete now"],
["Informe sua data de nascimento, peso e altura. Leva 1 minuto.","Indica tu fecha de nacimiento, peso y estatura. Toma 1 minuto.","Enter your date of birth, weight and height. Takes 1 minute."],
["Data de nascimento","Fecha de nacimiento","Date of birth"],
["Período de experiência","Período de prueba","Trial period"],["Sua experiência terminou","Tu período de prueba terminó","Your trial has ended"],
["Já contratei","Ya contraté","I've signed up"],
/* materiais */
["Ritmo: cadastre sua marca em Evolução","Ritmo: registra tu marca en Evolución","Pace: add your personal best in Progress"],
["Veja como fazer este treino","Mira cómo hacer este entrenamiento","See how to do this workout"],
["Rodagem com Fartlek","Rodaje con fartlek","Easy run with fartlek"],["Tiros curtos e médios","Series cortas y medias","Short and medium intervals"],["Tiros longos","Series largas","Long intervals"],["Treino de morro","Entrenamiento en cuesta","Hill workout"],["Circuitos","Circuitos","Circuits"],
["Abrir","Abrir","Open"],["Calculadora de ritmo","Calculadora de ritmo","Pace calculator"],["Velocidade","Velocidad","Speed"],
["Previsão de provas","Predicción de carreras","Race predictions"],["A partir do resultado de um teste","A partir del resultado de una prueba","Based on a test result"],
["Teste feito","Prueba realizada","Test taken"],["Teste de 1 km","Prueba de 1 km","1 km test"],["Teste de 3 km","Prueba de 3 km","3 km test"],["Teste de 12 minutos","Prueba de 12 minutos","12-minute test"],
["Tempo do teste","Tiempo de la prueba","Test time"],["Distância percorrida em 12 minutos (metros)","Distancia recorrida en 12 minutos (metros)","Distance covered in 12 minutes (meters)"],
["Tempo previsto","Tiempo previsto","Predicted time"],
["Estratégia de prova","Estrategia de carrera","Race strategy"],["Monte o ritmo de cada quilômetro para bater a sua meta","Arma el ritmo de cada kilómetro para lograr tu meta","Plan the pace of each kilometer to hit your goal"],
["21 km (meia)","21 km (media)","21 km (half)"],["42 km (maratona)","42 km (maratón)","42 km (marathon)"],["Estratégia","Estrategia","Strategy"],
["Ritmo constante","Ritmo constante","Even pace"],["Ritmo negativo (negative split)","Ritmo negativo (negative split)","Negative split"],["Ritmo progressivo","Ritmo progresivo","Progressive pace"],
["Estratégia conservadora","Estrategia conservadora","Conservative strategy"],["Estratégia agressiva","Estrategia agresiva","Aggressive strategy"],["Ritmo por segmentos","Ritmo por segmentos","Pace by segments"],["Por esforço (RPE)","Por esfuerzo (RPE)","By effort (RPE)"],
["Incluir hidratação e carboidrato","Incluir hidratación y carbohidratos","Include hydration and carbs"],["Prova e data (opcional)","Carrera y fecha (opcional)","Race and date (optional)"],
["Montar estratégia","Armar estrategia","Build strategy"],["Guia das estratégias","Guía de estrategias","Strategy guide"],
["Como funciona cada estratégia e quando usar. Toque para abrir.","Cómo funciona cada estrategia y cuándo usarla. Toca para abrir.","How each strategy works and when to use it. Tap to open."],
["O que é:","Qué es:","What it is:"],["Por que funciona:","Por qué funciona:","Why it works:"],["Quando usar:","Cuándo usar:","When to use it:"],
["Todas as provas.","Todas las carreras.","All races."],["Iniciantes e provas longas.","Principiantes y carreras largas.","Beginners and long races."],
["21 e 42 km.","21 y 42 km.","21 and 42 km."],["5, 10, 21 e 42 km.","5, 10, 21 y 42 km.","5, 10, 21 and 42 km."],["5 e 10 km, atletas experientes.","5 y 10 km, atletas con experiencia.","5 and 10 km, experienced athletes."],
["5, 10, 21 e 42 km, para quem já sabe controlar a largada.","5, 10, 21 y 42 km, para quien ya sabe controlar la salida.","5, 10, 21 and 42 km, for those who can already control the start."],
["Todos os quilômetros no mesmo ritmo, o ritmo médio da meta.","Todos los kilómetros al mismo ritmo, el ritmo promedio de la meta.","Every kilometer at the same pace, the average pace of your goal."],
["É a forma mais econômica de correr: o corpo gasta energia de maneira uniforme, sem picos. Boa para quem está começando ou quer chegar com previsibilidade.","Es la forma más económica de correr: el cuerpo gasta energía de manera uniforme, sin picos. Buena para quien está empezando o quiere llegar con previsibilidad.","It's the most economical way to run: your body spends energy evenly, without spikes. Good for beginners or anyone who wants predictability."],
["A primeira metade um pouco mais lenta e a segunda um pouco mais rápida.","La primera mitad un poco más lenta y la segunda un poco más rápida.","The first half a little slower and the second half a little faster."],
["A prova em três blocos: começa um pouco abaixo da meta, mantém no meio e acelera no último terço.","La carrera en tres bloques: empieza un poco por debajo de la meta, mantiene en el medio y acelera en el último tercio.","The race in three blocks: start a little below goal pace, hold in the middle and speed up in the final third."],
["O aumento é feito aos poucos, cerca de 10% por semana, para ossos, tendões e músculos se adaptarem. Subir rápido demais aumenta muito o risco de lesão e de","El aumento se hace de a poco, cerca de un 10% por semana, para que huesos, tendones y músculos se adapten. Subir demasiado rápido aumenta mucho el riesgo de lesión y de","The increase is gradual, about 10% per week, so bones, tendons and muscles can adapt. Ramping up too fast greatly increases the risk of injury and of"],
["Você vai chegando lá conforme sua experiência e sua adaptação ao treino","Irás llegando allí según tu experiencia y tu adaptación al entrenamiento","You'll get there as your experience and adaptation to training allow"],
["É uma estimativa (fórmula de Riegel). Quanto mais curto o teste, mais otimista tende a ser a previsão para as provas longas: ela depende do treino específico para cada distância.","Es una estimación (fórmula de Riegel). Cuanto más corta la prueba, más optimista tiende a ser la predicción para las carreras largas: depende del entrenamiento específico para cada distancia.","It's an estimate (Riegel formula). The shorter the test, the more optimistic the prediction tends to be for long races: it depends on training specific to each distance."],
["Poupa energia no começo, quando a empolgação e a multidão puxam o ritmo, e deixa força para o final. É a estratégia da maioria dos recordes em provas longas. Diferença entre as metades: cerca de 1% nos 5 e 10 km, 1,5% na meia e 2% na maratona.","Ahorra energía al comienzo, cuando la emoción y la multitud aceleran el ritmo, y deja fuerza para el final. Es la estrategia de la mayoría de los récords en carreras largas. Diferencia entre las mitades: cerca de 1% en 5 y 10 km, 1,5% en la media y 2% en el maratón.","Saves energy early, when excitement and the crowd push the pace, and leaves strength for the finish. It's the strategy behind most long-distance records. Difference between halves: about 1% in 5 and 10 km, 1.5% in the half and 2% in the marathon."],
["É uma variação do negativo, mais fácil de executar porque cada bloco tem um ritmo claro. Cerca de 2% de diferença entre os blocos.","Es una variación del negativo, más fácil de ejecutar porque cada bloque tiene un ritmo claro. Cerca de 2% de diferencia entre los bloques.","A variation of the negative split, easier to execute because each block has a clear pace. About 2% difference between blocks."],
["Os primeiros 20% mais lentos (cerca de 3%), acelerando aos poucos até o ritmo da meta e mantendo até o fim.","El primer 20% más lento (cerca de 3%), acelerando poco a poco hasta el ritmo de la meta y manteniéndolo hasta el final.","The first 20% slower (about 3%), gradually speeding up to goal pace and holding it to the end."],
["Reduz o risco de quebrar no final. Indicada para a primeira prova na distância, dias de calor ou quando o atleta não tem certeza do seu ritmo.","Reduce el riesgo de quebrarse al final. Indicada para la primera carrera en la distancia, días de calor o cuando el atleta no está seguro de su ritmo.","Reduces the risk of hitting the wall late. Recommended for your first race at the distance, hot days, or when you're unsure of your pace."],
["Os primeiros 20% um pouco mais rápidos (cerca de 2%) e depois um ritmo levemente mais lento.","El primer 20% un poco más rápido (cerca de 2%) y luego un ritmo levemente más lento.","The first 20% a little faster (about 2%), then a slightly slower pace."],
["Usada para ganhar posição ou aproveitar o começo descansado. Tem maior risco de queda no final, por isso fica restrita a provas curtas e atletas experientes.","Se usa para ganar posición o aprovechar el comienzo descansado. Tiene mayor riesgo de bajón al final, por eso se limita a carreras cortas y atletas con experiencia.","Used to gain position or take advantage of fresh legs early on. It carries a higher risk of fading late, so it's limited to short races and experienced athletes."],
["A prova dividida em blocos com uma missão cada: controlar, manter e soltar.","La carrera dividida en bloques con una misión cada uno: controlar, mantener y soltar.","The race split into blocks with one mission each: control, hold and release."],
["Ajuda a cabeça em provas longas: em vez de pensar nos 21 ou 42 km, o atleta pensa só no bloco atual. Na maratona: até o km 10 controle, do 10 ao 30 ritmo da meta, do 30 ao 37 manter e no final soltar.","Ayuda a la cabeza en carreras largas: en vez de pensar en los 21 o 42 km, el atleta piensa solo en el bloque actual. En el maratón: hasta el km 10 controla, del 10 al 30 ritmo de la meta, del 30 al 37 mantén y al final suelta.","Helps your mind in long races: instead of thinking about the 21 or 42 km, you focus only on the current block. In the marathon: control until km 10, goal pace from 10 to 30, hold from 30 to 37 and release at the end."],
["Complemento de todas as estratégias: o atleta controla a prova também pela sensação de esforço, de 0 a 10.","Complemento de todas las estrategias: el atleta controla la carrera también por la sensación de esfuerzo, de 0 a 10.","A complement to every strategy: you also control the race by perceived effort, from 0 to 10."],
["Calor, vento e subidas mudam o ritmo possível no dia. Quando o relógio e o esforço discordam, vale o esforço. Até 1/3 da prova: esforço 5 a 6; no meio: 6 a 7; no último terço: 8 a 9.","El calor, el viento y las subidas cambian el ritmo posible del día. Cuando el reloj y el esfuerzo no coinciden, vale el esfuerzo. Hasta 1/3 de la carrera: esfuerzo 5 a 6; en el medio: 6 a 7; en el último tercio: 8 a 9.","Heat, wind and hills change the pace that's possible on the day. When your watch and your effort disagree, trust effort. Up to 1/3 of the race: effort 5 to 6; middle: 6 to 7; last third: 8 to 9."],
["Ex.: 2800","Ej.: 2800","E.g.: 2800"],["Ex.: Corrida de Brusque, 17/01","Ej.: Maratón de Lima, 17/01","E.g.: City Half, 17/01"]
];
var MAP={es:{},en:{}};
D.forEach(function(r){MAP.es[r[0]]=r[1];MAP.en[r[0]]=r[2]});

/* ---------- padrões com números / nomes: [regex, es, en] ($1.. = grupos) ---------- */
var P=[
[/^(▶ )?Vídeo (\d+): (.+)$/,function(m,L){return (m[1]||"")+"Video "+m[2]+": "+L(m[3])}],
[/^(Rodagem|Longão|Regenerativo|Fartlek|Progressivos|Tempo run|Teste|Aceleração|Intervalado)( (ritmo )?[\d,.]+ ?(%|km|m|min)?)$/,function(m,L,l){return L(m[1])+(m[2]).replace(" ritmo ",l==="es"?" ritmo ":" pace ")}],
[/^Bora, (.+)!$/,"¡Vamos, $1!","Let's go, $1!"],
[/^Quase lá, (.+)!$/,"¡Casi listo, $1!","Almost there, $1!"],
[/^(Aquecimento|Desaquecimento|Principal|Força)( · (.+))?$/,function(m,L){return L(m[1])+(m[3]?" · "+m[3]:"")}],
[/^tempo (.+)$/,"tiempo $1","time $1"],
[/^Intensidade (\d+)%( do (.+))?$/,function(m,L,l){return (l==="es"?"Intensidad ":"Intensity ")+m[1]+"%"+(m[3]?(l==="es"?" del ":" of ")+trObj(m[3],l):"")}],
[/^Ritmo da meta: (.+)$/,"Ritmo de la meta: $1","Goal pace: $1"],
[/^Ritmo (.+)$/,"Ritmo $1","Pace $1"],
[/^pausa (.+)$/,"pausa $1","rest $1"],[/^em (\d[\d:]*)$/,"en $1","in $1"],
[/^(.+) total$/,"$1 en total","$1 total"],
[/^(\d+) repetições$/,"$1 repeticiones","$1 reps"],
[/^total (.+)$/,"total $1","total $1"],
[/^\((.+) forte \+ (.+) leve\)$/,"($1 fuerte + $2 suave)","($1 hard + $2 easy)"],
[/^(\d+ × )?\((.+) forte \+ (.+) leve\)(.*)$/,function(m,L,l){return (m[1]||"")+"("+m[2]+(l==="es"?" fuerte + ":" hard + ")+m[3]+(l==="es"?" suave)":" easy)")+m[4].replace(/total/,"total")}],
[/^(\d+) anos$/,"$1 años","$1 years old"],
[/^Vence em (\d+) dias?$/,function(m,L,l){var n=+m[1];return l==="es"?"Vence en "+n+" día"+(n===1?"":"s"):"Due in "+n+" day"+(n===1?"":"s")}],
[/^Venceu há (\d+) dias?$/,function(m,L,l){var n=+m[1];return l==="es"?"Venció hace "+n+" día"+(n===1?"":"s"):"Overdue by "+n+" day"+(n===1?"":"s")}],
[/^Vence hoje$/,"Vence hoy","Due today"],
[/^ref\. (.+)$/,"ref. $1","ref. $1"],
[/^faltam (.+)$/,function(m,L,l){return (l==="es"?"faltan ":"in ")+tdur(m[1],l)}],
[/^meta (.+)$/,"meta $1","goal $1"],[/^feito (.+)$/,"hecho $1","done $1"],
[/^Bem-estar (\d+)\/100$/,"Bienestar $1/100","Well-being $1/100"],
[/^sono (.+)$/,"sueño $1","sleep $1"],[/^FC repouso (\d+)$/,"FC en reposo $1","resting HR $1"],[/^dor (\d)\/5( \(.+\))?$/,"dolor $1/5$2","soreness $1/5$2"],
[/^PSE (\d+|—)$/,"PSE $1","RPE $1"],
[/^(\d+) de (\d+) treinos feitos$/,"$1 de $2 entrenamientos hechos","$1 of $2 workouts done"],
[/^Esta semana: (.+)$/,"Esta semana: $1","This week: $1"],
[/^(\d+) a (\d+) km por semana$/,"$1 a $2 km por semana","$1 to $2 km per week"],
[/^(.+) por semana$/,"$1 por semana","$1 per week"],
[/^Últimas 4 semanas \((.+)\)$/,"Últimas 4 semanas ($1)","Last 4 weeks ($1)"],
[/^Volume de referência$/,"Volumen de referencia","Reference volume"],
[/^fase (preparatória \(base\)|de desenvolvimento \(específico\)|competitiva|de transição)( \(pela sua próxima prova\))?$/,function(m,L,l){
  var n={"preparatória (base)":["preparatoria (base)","preparatory (base) phase"],"de desenvolvimento (específico)":["de desarrollo (específica)","development (specific) phase"],"competitiva":["competitiva","competitive phase"],"de transição":["de transición","transition phase"]}[m[1]];
  return (l==="es"?"fase "+n[0]:n[1])+(m[2]?(l==="es"?" (según tu próxima carrera)":" (based on your next race)"):"")}],
[/^Depois: (.+) \((.+)\)$/,"Después: $1 ($2)","Next: $1 ($2)"],
[/^Calendário (\d{4})$/,"Calendario $1","Calendar $1"],
[/^Nenhuma prova marcada em (\d{4})\.$/,"Ninguna carrera marcada en $1.","No races scheduled in $1."],
[/^Ver todas \((\d+)\)$/,"Ver todas ($1)","See all ($1)"],
[/^Melhor marca (.+) · (.+)$/,"Mejor marca $1 · $2","Personal best $1 · $2"],
[/^Teste (.+) · (.+) \((.+)\)$/,"Prueba $1 · $2 ($3)","Test $1 · $2 ($3)"],
[/^Mensalidade de (.+)$/,"Mensualidad de $1","Monthly fee for $1"],
[/^Sua mensalidade está atrasada desde (.+)\.?$/,"Tu mensualidad está atrasada desde $1.","Your monthly fee has been overdue since $1."],
[/^Seu período de experiência foi até (.+?)\.?$/,"Tu período de prueba fue hasta $1.","Your trial period lasted until $1."]
];

/* tipos de treino e demais termos usados dentro de frases */
function trObj(s,l){var m=MAP[l];return m[s]||s}
function trSimple(s,l){return MAP[l][s]||s}
function tdur(s,l){ // "2 semanas e 3 dias"
  var one={es:{semana:"semana",dia:"día"},en:{semana:"week",dia:"day"}}[l];
  return s.replace(/(\d+) (semanas?|dias?)/g,function(_,n,w){var k=w.indexOf("semana")===0?"semana":"dia",pl=+n!==1;
    return n+" "+one[k]+(pl?"s":"")}).replace(/ e /g,l==="es"?" y ":" and ");
}

/* l = idioma de destino ("es" ou "en"); devolve null se nada mudou */
function conv(s,l){
  if(!s||!/[A-Za-zÀ-ÿ]/.test(s))return null;
  var cands=[[s.match(/^\s*/)[0],s.match(/\s*$/)[0]],[s.match(/^[\s·.]*/)[0],s.match(/[\s·.]*$/)[0]],[s.match(/^[\s·.]*/)[0],s.match(/[\s·.:]*$/)[0]]];
  for(var c=0;c<cands.length;c++){
    var lead=cands[c][0],trail=cands[c][1],t=s.slice(lead.length,s.length-trail.length);if(!t)continue;
    var r=whole(t,l);if(r!==null)return lead+r+trail;
  }
  return null;
}
function whole(t,l){
  var r=one(t,l);
  if(r===null&&t.indexOf(" · ")>0){ // partes separadas por " · " (ex.: "6,7 km · 40 min · 5:58/km · PSE 6 · Bem")
    var parts=t.split(" · "),ch=false,out=parts.map(function(p){var x=one(p,l);if(x===null)return p;ch=true;return x});
    if(ch)r=out.join(" · ");
  }
  if(r===null&&t.indexOf("; ")>0){
    var pp=t.split("; "),c3=false,o3=pp.map(function(p){var x=whole(p,l);if(x===null)return p;c3=true;return x});
    if(c3)r=o3.join("; ");
  }
  if(r===null&&t.indexOf("; ")>0){
    var pp=t.split("; "),c3=false,o3=pp.map(function(p){var x=whole(p,l);if(x===null)return p;c3=true;return x});
    if(c3)r=o3.join("; ");
  }
  if(r===null&&/\n/.test(t)){ // quebras de linha dentro do texto
    var seg=t.split(/(\s*\n\s*)/),ch2=false,o2=seg.map(function(p){if(/^\s*$/.test(p))return p;var x=one(p,l);if(x===null)return p;ch2=true;return x});if(ch2)r=o2.join("");
  }
  return r;
}
function one(t,l){
  var M=MAP[l],d=M[t];if(d!==undefined)return d;
  var Lk=function(k){return M[k]||k};
  for(var i=0;i<P.length;i++){var m=t.match(P[i][0]);if(!m)continue;
    var f=P[i][1];
    if(typeof f==="function")return f(m,Lk,l);
    return t.replace(P[i][0],P[i][l==="es"?1:2]);}
  return null;
}
function dec(x,l){return l==="en"?x.replace(/(\d),(\d{1,2})(?!\d)/g,"$1.$2"):x}

/* ---------- aplicação no DOM ---------- */
var ATTR=["placeholder","title","aria-label"];
function skip(n){for(var e=n.nodeType===1?n:n.parentNode;e;e=e.parentNode){if(e.nodeType===1&&(e.hasAttribute("data-notr")||e.nodeName==="SCRIPT"||e.nodeName==="STYLE"))return true}return false}
function doText(n,l,force){if(skip(n)||(!force&&n.__o===n.data)||(n.parentNode&&n.parentNode.nodeName==="TEXTAREA"))return;var r=conv(n.data,l);r=dec(r===null?n.data:r,l);if(r!==n.data){n.__o=r;n.data=r}}
function doEl(el,l){
  if(el.nodeType!==1||skip(el))return;
  ATTR.forEach(function(a){var v=el.getAttribute&&el.getAttribute(a);if(v){var r=conv(v,l);if(r!==null&&r!==v)el.setAttribute(a,r)}});
}
function walk(root,l,force){
  if(root.nodeType===3){doText(root,l,force);return}
  if(root.nodeType!==1)return;
  doEl(root,l);var all=root.querySelectorAll("*");for(var i=0;i<all.length;i++)doEl(all[i],l);
  var w=document.createTreeWalker(root,NodeFilter.SHOW_TEXT),n;while(n=w.nextNode())doText(n,l,force);
}
var api={
  lang:lang,enabled:true,locale:function(l){return LOC[l||lang]},LANGS:LANGS,
  /* traduz um texto do app (pt -> l). Sem l, usa o idioma da tela. */
  tl:function(s,l){l=l||lang;if(l==="pt"||typeof s!=="string")return s;var r=conv(s,l);return dec(r===null?s:r,l)},
  t:function(s){return api.tl(s,lang)},
  /* traduz uma parte da tela, uma vez, para o idioma l (ex.: relatório do treinador) */
  applyTo:function(root,l){if(l&&l!=="pt"&&root)walk(root,l,true)},
  /* acrescenta pares [pt, es, en] ao dicionário */
  addPatterns:function(rows){P.unshift.apply(P,rows)},
  addPairs:function(rows){rows.forEach(function(r){if(r[0]){MAP.es[r[0]]=r[1];MAP.en[r[0]]=r[2]}})},
  picker:function(){return '<select id="langSel" data-notr aria-label="Idioma / Language" class="langsel">'+LANGS.map(function(l){return '<option value="'+l[0]+'"'+(l[0]===lang?" selected":"")+'>'+l[1]+'</option>'}).join("")+'</select>'},
  set:function(l){try{localStorage.setItem(KEY,l)}catch(e){}location.reload()},
  off:function(){api.enabled=false},on:function(){api.enabled=true;if(lang!=="pt")walk(document.body,lang)}
};
window.TORUN_I18N=api;
document.documentElement.lang=LOC[lang];
document.addEventListener("change",function(e){if(e.target&&e.target.id==="langSel")api.set(e.target.value)});
if(lang!=="pt"){
  var start=function(){
    walk(document.body,lang);
    new MutationObserver(function(ms){if(!api.enabled)return;ms.forEach(function(m){
      if(m.type==="childList")m.addedNodes.forEach(function(n){walk(n,lang)});
      else if(m.type==="characterData")doText(m.target,lang);
    })}).observe(document.body,{childList:true,subtree:true,characterData:true});
  };
  if(document.body)start();else document.addEventListener("DOMContentLoaded",start);
}
})();
