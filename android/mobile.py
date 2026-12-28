s=open('../web/prueba_de_juego.html',encoding='utf-8',newline='').read()
def r(a,b):
    global s
    n=s.count(a); assert n==1,(a,n); s=s.replace(a,b)
r('<p>Arrastrá en la cancha o usá <span class="keycap"><em>WASD</em></span></p>','<p>Arrastrá en la cancha para moverte</p>')
r('>Plancha (SHIFT)<','>Plancha<'); r('>Recibir (SPACE)<','>Recibir<')
r('(<span class="keycap"><em>← ↑ → ↓</em></span> o clic en la cancha)','y tocá un botón o al atacante')
r(' o <span class="keycap"><em>SPACE</em></span>: saltás.',': saltás.')
r('`${ARROW[i]} ${o.back','`${o.back')
r('</style>','''/* Android */\r
body.armando #armMsg{display:none}\r
body.armando canvas{height:max(240px,min(calc(100dvh - 270px),calc((100vw - 8px)*1.637)))!important}\r
.keys,.keycap{display:none!important}\r
body{overscroll-behavior:none;user-select:none;-webkit-user-select:none;touch-action:manipulation}\r
input,select{user-select:text;-webkit-user-select:text}\r
button:hover:not(:disabled){border-color:var(--sombra)}\r
</style>''')
r('</script>','''// Android: botón Atrás y vibración\r
window.androidBack = () => {\r
    if (inMenu() && !buttons().some(b => b.textContent.includes('Volver'))) return 'exit';\r
    back(); return 'ok';\r
};\r
for (const [k, ms] of [['spike', 35], ['block', 60], ['perfect', 25]]) {\r
    const f = SFX[k]; SFX[k] = (...a) => { navigator.vibrate?.(ms); return f(...a); };\r
}\r
</script>''')
open('assets/index.html','w',encoding='utf-8',newline='').write(s)
