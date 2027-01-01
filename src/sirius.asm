; ==========================================================================
; Sirius' Turmoil - ROM de 16 KB
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x08000


; ----------------------------------------------------------------------
; DATOS cabecera: "AB" y la direccion de INIT, 0xA125
;   0x8000..0x8004  (4 bytes)
DATA_cabecera:
	defb 041h,042h,025h,0a1h	; 8000

; ======================================================================
; CODIGO 0x8004..0x85de  (1498 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== UNA VUELTA DEL JUEGO, EN LA INTERRUPCION =====
; ----------------------------------------------------------------------
interrupcion:		; Todo el juego va aqui, una vez por cuadro
	call azar_y_reloj		;8004   ; el azar y el reloj
	call manda_los_sprites		;8007   ; los sprites
	ld a,(0c2c1h)		;800a   ; FFh, se acabo la partida
	or a			;800d   ; ¿se acabo la partida?
	jr z,mira_los_mandos		;800e
	ld ix,0c080h		;8010   ; la mesa del sonido. No se lee
	cp 03fh		;8014
	jr z,partida_acabada		;8016   ; Dos tonos que se turnan, y al principio
	ld hl,0c2c4h		;8018   ; cuenta cuadros
	ld a,(hl)			;801b   ; cuenta cuadros
	and 007h		;801c   ; ¿justo en una casilla?
	cp 007h		;801e
	jp nz,fin_del_cuadro		;8020
	ld hl,0c2cfh		;8023   ; lo que falta para otro paso del final
	dec (hl)			;8026   ; lo que falta para otro paso del final
	jr nz,tono_que_baja		;8027
	ld a,03fh		;8029
	ld (0c2c1h),a		;802b   ; FFh, se acabo la partida
	ld (0c2cfh),a		;802e   ; lo que falta para otro paso del final
	xor a			;8031
	ld (ix+003h),a		;8032   ; voz A: tono, parte fina
	ld (ix+004h),a		;8035   ; voz A: tono, parte gruesa, y volumen
	jp fin_del_cuadro		;8038
tono_que_baja:
	ld a,(hl)			;803b
	call por_dieciseis		;803c   ; A, en DE
	ld (ix+003h),e		;803f   ; voz A: tono, parte fina
	ld a,d			;8042
	or 0d0h		;8043
	ld (ix+004h),a		;8045   ; voz A: tono, parte gruesa, y volumen
	jp fin_del_cuadro		;8048
partida_acabada:		; Dos tonos que se turnan, y al principio
	ld iy,0c2cfh		;804b   ; lo que falta para otro paso del final
	bit 5,(iy+000h)		;804f
	ld a,0c0h		;8053
	jr nz,uno_de_los_dos		;8055
	ld a,0cch		;8057
uno_de_los_dos:
	call por_dieciseis		;8059   ; A, en DE
	ld (ix+003h),e		;805c   ; voz A: tono, parte fina
	ld a,d			;805f
	or 0d0h		;8060
	ld (ix+004h),a		;8062   ; voz A: tono, parte gruesa, y volumen
	ld a,(0c2c4h)		;8065   ; cuenta cuadros
	bit 0,a		;8068
	jp nz,fin_del_cuadro		;806a
	dec (iy+000h)		;806d
	jp nz,fin_del_cuadro		;8070
	ld a,(0c2d2h)		;8073   ; el nivel elegido
	dec a			;8076
	ld (0c2afh),a		;8077   ; el nivel, de 1 a 9
	call a_la_demostracion		;807a
mira_los_mandos:
	ld a,(0c2cah)		;807d   ; lo que falta del cambio de nivel
	or a			;8080   ; ¿cambiando de nivel?
	jp nz,musica_y_ruidos		;8081
	call lee_los_mandos		;8084   ; Los dos a la vez, y el teclado
	ld ix,0c2cdh		;8087   ; el boton 1 o la tecla
	ld a,(0c2c7h)		;808b   ; distinto de cero, la demostracion
	or a			;808e   ; ¿es la demostracion?
	jr z,mira_INTRO		;808f
	bit 6,(ix+000h)		;8091   ; el boton del mando 1
	jr nz,empieza_la_partida		;8095
	bit 6,(ix+001h)		;8097   ; y el del 2
	jr nz,empieza_la_partida		;809b
mira_INTRO:
	ld a,(0c2cdh)		;809d   ; el boton 1 o la tecla
	cp 00ah		;80a0   ; ¿INTRO?
	jr nz,mira_la_pausa		;80a2
empieza_la_partida:
	xor a			;80a4
	ld (0c2c7h),a		;80a5   ; distinto de cero, la demostracion
	ld (0c2adh),a		;80a8   ; los niveles que lleva
	ld a,004h		;80ab   ; cuatro naves
	ld (0c2c9h),a		;80ad   ; las naves que quedan
	ld (0c286h),a		;80b0   ; 1, pasa de nivel en cuanto pueda
	call puntos_a_cero		;80b3
	ld hl,0c2afh		;80b6   ; el nivel, de 1 a 9
	ld a,(0c2d2h)		;80b9   ; el nivel elegido
	or a			;80bc   ; ¿habia elegido nivel?
	jr nz,pon_el_nivel		;80bd
	ld a,(hl)			;80bf   ; el nivel, de 1 a 9
	ld (0c2d2h),a		;80c0   ; el nivel elegido
pon_el_nivel:
	call carga_el_nivel		;80c3   ; Cuantos a la vez y cuantos hay que matar
	jp pinta_el_marcador_y_vuelve		;80c6
mira_la_pausa:
	ld a,(0c2c7h)		;80c9   ; distinto de cero, la demostracion
	or a			;80cc   ; ¿es la demostracion?
	jr nz,juega		;80cd
	ld a,(0c2ach)		;80cf   ; 80h, en pausa
	or a			;80d2   ; ¿en pausa?
	jr z,mira_ESC		;80d3
	ld hl,0c2cch		;80d5   ; 80h, ya ha pulsado la pausa
	ld a,(hl)			;80d8   ; 80h, ya ha pulsado la pausa
	or a			;80d9
	jr z,sigue_en_pausa		;80da
	ld a,(0c2cdh)		;80dc   ; el boton 1 o la tecla
	or a			;80df   ; ¿ESC?
	jp z,fin_del_cuadro		;80e0
	res 7,(hl)		;80e3
	jp fin_del_cuadro		;80e5
sigue_en_pausa:
	ld a,(0c2ceh)		;80e8   ; la palanca y el boton 2
	bit 6,a		;80eb
	jr nz,acaba_la_pausa		;80ed
	ld a,(0c2cdh)		;80ef   ; el boton 1 o la tecla
	or a			;80f2   ; ¿ESC?
	jp nz,fin_del_cuadro		;80f3
acaba_la_pausa:
	xor a			;80f6
	ld (0c2ach),a		;80f7   ; 80h, en pausa
	ld (0c2d1h),a		;80fa   ; 80h, lleva mucho sin tocar nada: pantalla apagada
	set 7,(hl)		;80fd
	jp juega		;80ff
mira_ESC:
	ld hl,0c2cch		;8102   ; 80h, ya ha pulsado la pausa
	bit 7,(hl)		;8105   ; ya estaba apretada
	jr z,empieza_la_pausa		;8107
	ld a,(0c2cdh)		;8109   ; el boton 1 o la tecla
	or a			;810c   ; ¿ESC?
	jp z,fin_del_cuadro		;810d
	res 7,(hl)		;8110
	jr fin_del_cuadro		;8112
empieza_la_pausa:
	ld a,(0c2cdh)		;8114   ; el boton 1 o la tecla
	or a			;8117   ; ¿ESC?
	jr nz,juega		;8118
	set 7,(hl)		;811a
	ld hl,0c2ach		;811c   ; 80h, en pausa
	set 7,(hl)		;811f   ; 80h, en pausa
	call calla		;8121   ; silencio
	jp fin_del_cuadro		;8124
juega:
	call elige_nivel		;8127   ; elegir nivel
	call mueve_los_bichos		;812a   ; los bichos
	call cambia_de_postura		;812d   ; su segunda postura
	ld a,(0c2b2h)		;8130   ; FFh, la nave ha explotado
	or a			;8133   ; ¿ha explotado?
	push af			;8134
	call nz,explota_la_nave		;8135   ; la explosion
	pop af			;8138
	jr nz,disparos_y_choques		;8139
	call sale_otro_bicho		;813b   ; sale otro bicho
	ld a,(0c2c8h)		;813e   ; los bichos que faltan para pasar de nivel
	or a			;8141   ; ¿faltan bichos?
	call nz,sale_un_premio		;8142   ; y un premio
	call mueve_la_nave		;8145   ; la nave
	ld a,(0c2c7h)		;8148   ; distinto de cero, la demostracion
	or a			;814b   ; ¿es la demostracion?
	push af			;814c
	call z,mira_si_acaba_el_nivel		;814d   ; nivel acabado?
	pop af			;8150
	jr z,disparos_y_choques		;8151
	ld a,(0c2c4h)		;8153   ; cuenta cuadros
	and 07fh		;8156
	cp 07fh		;8158
	call z,color_de_las_paredes		;815a   ; Cada nivel, un color
disparos_y_choques:
	call se_abre_el_premio		;815d   ; Si nadie lo ha cogido, se convierte en la bala que rebota
	call mueve_los_disparos		;8160
	call mira_los_disparos		;8163   ; Cada uno, con el bicho de su calle
	ld hl,0c2c6h		;8166   ; lo que queda del premio por sumar
	ld a,(hl)			;8169   ; lo que queda del premio por sumar
	or a			;816a
	call nz,suma_el_premio		;816b   ; Ochenta veces diez, con ruido
	ld a,(0c2c7h)		;816e   ; distinto de cero, la demostracion
	or a			;8171   ; ¿es la demostracion?
	jr nz,fin_del_cuadro		;8172
musica_y_ruidos:
	ld hl,(0c2c2h)		;8174   ; el ruido que suena
	ld a,h			;8177
	or l			;8178
	call nz,toca_el_ruido		;8179
	ld hl,(0c2bfh)		;817c   ; la musica que suena en la voz B
	ld a,h			;817f
	or l			;8180
	call nz,toca_la_musica		;8181   ; Un byte por cuadro, hasta FEh
fin_del_cuadro:
	call al_chip_de_sonido		;8184   ; Lo apuntado en C080
	call cambio_de_nivel		;8187   ; Las rayas de colores, mientras dura
	ld hl,0c2d1h		;818a   ; 80h, lleva mucho sin tocar nada: pantalla apagada
	bit 7,(hl)		;818d   ; 80h, lleva mucho sin tocar nada: pantalla apagada
	jr z,pantalla_encendida		;818f
	ld bc,0a201h		;8191   ; pantalla apagada
	call 00047h		;8194   ; BIOS WRTVDP - Writes data in the VDP-register
	jr pinta_el_marcador_y_vuelve		;8197
pantalla_encendida:
	ld bc,0e201h		;8199
	call 00047h		;819c   ; BIOS WRTVDP - Writes data in the VDP-register
pinta_el_marcador_y_vuelve:
	call pinta_el_marcador		;819f
	ret			;81a2
partida_nueva:
	ld bc,08001h		;81a3
	call 00047h		;81a6   ; BIOS WRTVDP - Writes data in the VDP-register
	ld hl,0c000h		;81a9   ; el mapa, 72 por 78
	ld de,0c001h		;81ac
	ld bc,00400h		;81af
	ld (hl),000h		;81b2
	ldir		;81b4   ; 1024 bytes
	ld a,001h		;81b6
	ld (0c288h),a		;81b8   ; en que calle esta la nave, de 1 a 7
	ld hl,0c2afh		;81bb   ; el nivel, de 1 a 9
	ld (hl),a			;81be   ; el nivel, de 1 a 9
	call carga_el_nivel		;81bf   ; Cuantos a la vez y cuantos hay que matar
	call vacia_las_calles		;81c2   ; todo fuera
	call calla		;81c5   ; silencio
	ld a,00fh		;81c8
	ld (0c2b7h),a		;81ca   ; la columna de la nave; 15, en el centro
	ld (0c2c7h),a		;81cd   ; distinto de cero, la demostracion
	ld hl,0184fh		;81d0   ; fila 2, columna 15
	ld (0c289h),hl		;81d3   ; donde se pinta la nave
	ld (0c2bah),hl		;81d6   ; donde esta el centro de la calle
	ld a,006h		;81d9
	ld (0c2bdh),a		;81db   ; lo que falta para poder cambiar de calle
	ld (0c287h),a		;81de   ; el fondo del tono de los ruidos
	ld hl,00033h		;81e1
	ld (0c2a6h),hl		;81e4   ; el azar
	ld iy,0c200h		;81e7   ; los puntos, en decimal empaquetado
	ld (iy+000h),000h		;81eb
	ld (iy+001h),000h		;81ef
	ld (iy+002h),000h		;81f3
monta_la_pantalla:
	call prepara_el_video		;81f7   ; SCREEN 2, con la pantalla apagada
	xor a			;81fa
	ld hl,00000h		;81fb   ; nada
	ld bc,04000h		;81fe
	call 00056h		;8201   ; BIOS FILVRM - Fills VRAM with value
	call carga_los_caracteres		;8204
	call carga_los_colores		;8207
	call pinta_las_calles		;820a
	call pinta_el_marcador		;820d
	call prepara_el_cambio_de_nivel		;8210   ; En otra pantalla que no se ve: rayas
	call manda_los_sprites		;8213
	call carga_los_dibujos_de_los_sprites		;8216
	call entra_en_la_calle		;8219   ; Solo si hay un premio
	di			;821c
	ld a,0c3h		;821d   ; un JP en el gancho
	ld (0fd9fh),a		;821f   ; el gancho de la interrupcion
	ld hl,interrupcion		;8222
	ld (0fda0h),hl		;8225
	xor a			;8228
	ld (0f3dbh),a		;8229
	nop			;822c   ; aqui hubo algo
	nop			;822d
	nop			;822e
	nop			;822f
	nop			;8230
	nop			;8231
	nop			;8232
	ld bc,0e201h		;8233
	call 00047h		;8236   ; BIOS WRTVDP - Writes data in the VDP-register
espera_mucho_rato:		; Sin hacer nada mas: todo lo hace la interrupcion
	ld a,(0c2c7h)		;8239   ; distinto de cero, la demostracion
	or a			;823c   ; ¿es la demostracion?
	jr z,espera_mucho_rato		;823d   ; Sin hacer nada mas: todo lo hace la interrupcion
	ld a,(0c2c5h)		;823f   ; cuenta cuadros
	cp 00ah		;8242   ; 2.560 cuadros de demostracion, y otra vez el titulo
	jr nz,espera_mucho_rato		;8244   ; Sin hacer nada mas: todo lo hace la interrupcion
	ld bc,08001h		;8246
	call 00047h		;8249   ; BIOS WRTVDP - Writes data in the VDP-register
	call titulo		;824c
	ld hl,00000h		;824f   ; nada
	ld (0c2c4h),hl		;8252   ; cuenta cuadros
	jr monta_la_pantalla		;8255
calla_las_tres_voces:
	ld a,008h		;8257   ; volumen de la voz A
otra_voz:
	ld e,000h		;8259
	call 00093h		;825b   ; BIOS WRTPSG - Writes data to PSG-register
	inc a			;825e
	cp 00bh		;825f
	jr c,otra_voz		;8261
	ret			;8263
al_chip_de_sonido:		; Lo apuntado en C080
	ld ix,0c080h		;8264   ; la mesa del sonido. No se lee
	ld hl,(0c2c2h)		;8268   ; el ruido que suena
	ld a,h			;826b
	or l			;826c
	jr nz,con_ruido		;826d
	ld a,007h		;826f   ; solo tonos
	ld e,0b8h		;8271
	call 00093h		;8273   ; BIOS WRTPSG - Writes data to PSG-register
	xor a			;8276
	ld e,(ix+003h)		;8277   ; voz A: tono, parte fina
	call 00093h		;827a   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(ix+004h)		;827d   ; voz A: tono, parte gruesa, y volumen
	and 00fh		;8280
	ld e,a			;8282
	ld a,001h		;8283   ; tono de la voz A, parte gruesa
	call 00093h		;8285   ; BIOS WRTPSG - Writes data to PSG-register
	jr volumenes_y_tonos		;8288
con_ruido:
	ld a,007h		;828a   ; que voces suenan, y cual lleva ruido
	ld e,0b1h		;828c   ; la voz A, ruido
	call 00093h		;828e   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,006h		;8291   ; periodo del ruido
	ld e,(ix+022h)		;8293   ; el periodo del ruido
	call 00093h		;8296   ; BIOS WRTPSG - Writes data to PSG-register
volumenes_y_tonos:
	ld a,(ix+004h)		;8299   ; voz A: tono, parte gruesa, y volumen
	srl a		;829c   ; entre 16
	srl a		;829e
	srl a		;82a0
	srl a		;82a2
	ld e,a			;82a4
	ld a,008h		;82a5   ; volumen de la voz A
	call 00093h		;82a7   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,002h		;82aa   ; tono de la voz B, parte fina
	ld e,(ix+00dh)		;82ac   ; voz B: tono, parte fina
	call 00093h		;82af   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(ix+00eh)		;82b2   ; voz B: tono, parte gruesa, y volumen
	and 00fh		;82b5
	ld e,a			;82b7
	ld a,003h		;82b8   ; tono de la voz B, parte gruesa
	call 00093h		;82ba   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(ix+00eh)		;82bd   ; voz B: tono, parte gruesa, y volumen
	srl a		;82c0   ; entre 16
	srl a		;82c2
	srl a		;82c4
	srl a		;82c6
	ld e,a			;82c8
	ld a,009h		;82c9   ; volumen de la voz B
	call 00093h		;82cb   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,004h		;82ce   ; tono de la voz C, parte fina
	ld e,(ix+017h)		;82d0   ; voz C: tono, parte fina
	call 00093h		;82d3   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(ix+018h)		;82d6   ; voz C: tono, parte gruesa, y volumen
	and 00fh		;82d9
	ld e,a			;82db
	ld a,005h		;82dc   ; el muro numero 5
	call 00093h		;82de   ; BIOS WRTPSG - Writes data to PSG-register
	ld a,(ix+018h)		;82e1   ; voz C: tono, parte gruesa, y volumen
	srl a		;82e4   ; entre 16
	srl a		;82e6
	srl a		;82e8
	srl a		;82ea
	ld e,a			;82ec
	ld a,00ah		;82ed   ; volumen de la voz C
	call 00093h		;82ef   ; BIOS WRTPSG - Writes data to PSG-register
	ret			;82f2
carga_los_caracteres:
	ld de,00000h		;82f3
	call a_un_tercio		;82f6
	ld de,00800h		;82f9
	call a_un_tercio		;82fc
	ld de,01000h		;82ff
a_un_tercio:
	ld hl,09357h		;8302   ; dibujos de los caracteres
	ld bc,00240h		;8305
	jp 0005ch		;8308   ; BIOS LDIRVM - Block transfers to VRAM from memory
carga_los_colores:
	ld b,003h		;830b
	ld hl,02000h		;830d   ; los colores de los caracteres, tercio 1
otro_tercio:
	push bc			;8310
	push hl			;8311
	ld a,0f0h		;8312   ; el muro numero 240
	ld bc,00050h		;8314
	call 00056h		;8317   ; BIOS FILVRM - Fills VRAM with value
	pop de			;831a
	push de			;831b
	ld hl,00050h		;831c
	add hl,de			;831f
	ex de,hl			;8320
	ld hl,091a7h		;8321   ; colores de los caracteres
	ld bc,001a8h		;8324
	call 0005ch		;8327   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;832a
	ld hl,00800h		;832b
	add hl,de			;832e
	pop bc			;832f
	djnz otro_tercio		;8330
	ret			;8332
color_de_las_paredes:		; Cada nivel, un color
	ld a,(0c2afh)		;8333   ; el nivel, de 1 a 9
	cp 004h		;8336   ; ¿del cuarto en adelante?
	jr c,color_al_azar		;8338
	ld a,(0c2adh)		;833a   ; los niveles que lleva
	srl a		;833d   ; entre 2
	ld a,010h		;833f   ; el muro numero 16
	jr c,pintalas		;8341
color_al_azar:
	ld a,(0c2a6h)		;8343   ; el azar
	and 0f0h		;8346
	cp 020h		;8348
	jr nc,pintalas		;834a
	ld a,0f0h		;834c   ; el muro numero 240
pintalas:
	ld c,a			;834e
	ld b,003h		;834f
	ld hl,02090h		;8351   ; los colores de los caracteres, tercio 1
otro_tercio_2:
	push bc			;8354
	push hl			;8355
	ld a,c			;8356
	ld bc,00018h		;8357
	call 00056h		;835a   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;835d
	ld de,00800h		;835e
	add hl,de			;8361   ; el tercio siguiente
	pop bc			;8362
	djnz otro_tercio_2		;8363
	ret			;8365
pinta_las_calles:
	ld hl,01800h		;8366   ; fila 0, columna 0
	ld bc,00300h		;8369
	ld a,00ah		;836c   ; hueco
	call 00056h		;836e   ; BIOS FILVRM - Fills VRAM with value
	ld hl,01822h		;8371   ; fila 1, columna 2
	ld bc,0001ch		;8374
	ld a,012h		;8377   ; pared
	call 00056h		;8379   ; BIOS FILVRM - Fills VRAM with value
	ld b,006h		;837c
	ld de,01882h		;837e
otra_pared:
	push bc			;8381
	push de			;8382
	ld bc,0001ch		;8383
	ld hl,090b4h		;8386   ; una raya
	call 0005ch		;8389   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;838c
	ld hl,00060h		;838d
	add hl,de			;8390
	ex de,hl			;8391
	pop bc			;8392
	djnz otra_pared		;8393
	ld a,012h		;8395   ; el muro numero 18
	ex de,hl			;8397
	ld bc,0001ch		;8398
	call 00056h		;839b   ; BIOS FILVRM - Fills VRAM with value
	ret			;839e
puntos_a_cero:
	ld b,003h		;839f
	ld hl,0c200h		;83a1   ; los puntos, en decimal empaquetado
otro_byte:
	ld (hl),000h		;83a4   ; los puntos, en decimal empaquetado
	inc hl			;83a6
	djnz otro_byte		;83a7
pinta_el_marcador:
	ld a,(0c2c7h)		;83a9   ; distinto de cero, la demostracion
	or a			;83ac   ; ¿es la demostracion?
	jr z,los_puntos		;83ad
	ld hl,0c2c5h		;83af   ; cuenta cuadros
	bit 1,(hl)		;83b2   ; cuenta cuadros
	jr z,mira_el_record		;83b4
	push hl			;83b6
	ld bc,00007h		;83b7
	ld hl,090d0h		;83ba   ; letrero de la demostracion
	ld de,0180dh		;83bd
	call 0005ch		;83c0   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;83c3
	dec hl			;83c4
	ld a,(hl)			;83c5
	and 03fh		;83c6
	cp 03fh		;83c8
	jr nz,nivel_y_naves		;83ca
	ld a,(0c2a6h)		;83cc   ; el azar
	and 0f0h		;83cf
	cp 020h		;83d1
	jr c,nivel_y_naves		;83d3
	ld hl,02058h		;83d5   ; los colores de los caracteres, tercio 1
	ld bc,00038h		;83d8
	call 00056h		;83db   ; BIOS FILVRM - Fills VRAM with value
	jr nivel_y_naves		;83de
mira_el_record:
	ld b,003h		;83e0
	ld hl,0c202h		;83e2   ; los puntos, en decimal empaquetado
	ld de,0c205h		;83e5   ; el record, en decimal empaquetado
	xor a			;83e8
compara:
	ld a,(de)			;83e9
	sbc a,(hl)			;83ea   ; los puntos, en decimal empaquetado
	dec hl			;83eb
	dec de			;83ec
	djnz compara		;83ed
	jr nc,record_o_puntos		;83ef   ; En la demostracion, unas veces uno y otras otro
	ld hl,0c200h		;83f1   ; los puntos, en decimal empaquetado
	ld de,0c203h		;83f4   ; el record, en decimal empaquetado
	ld bc,00003h		;83f7
	ldir		;83fa   ; 3 bytes
record_o_puntos:		; En la demostracion, unas veces uno y otras otro
	ld a,(0c2c5h)		;83fc   ; cuenta cuadros
	bit 0,a		;83ff
	ld a,060h		;8401   ; el muro numero 96
	ld hl,0c203h		;8403   ; el record, en decimal empaquetado
	jr nz,pintalos		;8406
los_puntos:
	ld a,0f0h		;8408   ; el muro numero 240
	ld hl,0c200h		;840a   ; los puntos, en decimal empaquetado
pintalos:
	push hl			;840d
	ld hl,02000h		;840e   ; los colores de los caracteres, tercio 1
	ld bc,00050h		;8411
	call 00056h		;8414   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;8417
	ld b,003h		;8418
	xor a			;841a
	ld de,0c100h		;841b   ; para montar letreros
dos_cifras:
	rld		;841e   ; saca una cifra
	ld (de),a			;8420
	inc de			;8421
	rld		;8422
	ld (de),a			;8424
	inc de			;8425
	rld		;8426
	inc hl			;8428
	djnz dos_cifras		;8429
	ld a,00ah		;842b
	ld (de),a			;842d
	ld de,0180dh		;842e
	ld hl,0c100h		;8431   ; para montar letreros
	ld bc,00007h		;8434
	call 0005ch		;8437   ; BIOS LDIRVM - Block transfers to VRAM from memory
nivel_y_naves:
	ld hl,0c2afh		;843a   ; el nivel, de 1 a 9
	ld de,0181bh		;843d
	ld bc,00001h		;8440
	call 0005ch		;8443   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,0c100h		;8446   ; para montar letreros
	ld a,(0c2c7h)		;8449   ; distinto de cero, la demostracion
	or a			;844c   ; ¿es la demostracion?
	jr nz,sin_naves		;844d
	ld (hl),03dh		;844f   ; para montar letreros
	inc hl			;8451
	ld (hl),03eh		;8452
	inc hl			;8454
	ld a,(0c2c9h)		;8455   ; las naves que quedan
	ld (hl),a			;8458
	jr pinta_las_naves		;8459
sin_naves:
	ld (hl),00ah		;845b
	inc hl			;845d
	ld (hl),00ah		;845e
	inc hl			;8460
	ld (hl),00ah		;8461
pinta_las_naves:
	ld hl,0c100h		;8463   ; para montar letreros
	ld de,01802h		;8466
	ld bc,00003h		;8469
	jp 0005ch		;846c   ; BIOS LDIRVM - Block transfers to VRAM from memory
manda_los_sprites:
	ld de,01b00h		;846f
	ld hl,0c206h		;8472   ; los sprites: los siete disparos, y tres por cada bicho
	ld bc,00080h		;8475
	jp 0005ch		;8478   ; BIOS LDIRVM - Block transfers to VRAM from memory
carga_los_dibujos_de_los_sprites:
	ld de,03800h		;847b
	ld hl,09647h		;847e
	ld bc,00660h		;8481
	jp 0005ch		;8484   ; BIOS LDIRVM - Block transfers to VRAM from memory
vacia_las_calles:
	ld b,008h		;8487
	ld hl,0c29dh		;8489   ; por cada calle: que hay en ella; F6h, nada
otra_calle:
	ld (hl),0f6h		;848c   ; por cada calle: que hay en ella; F6h, nada
	inc hl			;848e
	djnz otra_calle		;848f
	ld hl,095cfh		;8491   ; sprites al empezar
	ld de,0c206h		;8494   ; los sprites: los siete disparos, y tres por cada bicho
	ld bc,00080h		;8497
	ldir		;849a   ; 128 bytes
	xor a			;849c
	ld (0c2beh),a		;849d   ; el tono del disparo
	ld (0c2a5h),a		;84a0   ; en que calle hay un premio por abrir
	ld (0c2b6h),a		;84a3   ; lo que falta para que el premio se eche a rodar
	ld (0c2aeh),a		;84a6   ; los bichos que hay a la vez
calla:
	ld hl,00000h		;84a9   ; nada
	ld (0c2c2h),hl		;84ac   ; el ruido que suena
	ld (0c2bfh),hl		;84af   ; la musica que suena en la voz B
	ld ix,0c080h		;84b2   ; la mesa del sonido. No se lee
	ld (ix+004h),000h		;84b6   ; voz A: tono, parte gruesa, y volumen
	ld (ix+00eh),000h		;84ba   ; voz B: tono, parte gruesa, y volumen
	ld (ix+018h),000h		;84be   ; voz C: tono, parte gruesa, y volumen
	ld (ix+022h),000h		;84c2   ; el periodo del ruido
	jp calla_las_tres_voces		;84c6
prepara_el_cambio_de_nivel:		; En otra pantalla que no se ve: rayas
	ld b,018h		;84c9
	ld de,00400h		;84cb
otro_renglon:
	ld hl,090d7h		;84ce   ; fondo del cambio de nivel 1
	bit 0,b		;84d1   ; uno si y otro no
	jr nz,pinta_el_renglon		;84d3
	ld hl,090f7h		;84d5   ; fondo del cambio de nivel 2
pinta_el_renglon:
	push bc			;84d8
	push hl			;84d9
	push de			;84da
	ld bc,00020h		;84db   ; 32 bytes
	call 0005ch		;84de   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;84e1
	ld hl,00020h		;84e2
	add hl,de			;84e5
	ex de,hl			;84e6
	pop hl			;84e7
	pop bc			;84e8
	djnz otro_renglon		;84e9
	ld b,003h		;84eb
	ld hl,0054eh		;84ed
hueco_para_el_numero:
	push bc			;84f0
	push hl			;84f1
	ld bc,00005h		;84f2
	ld a,00ah		;84f5
	call 00056h		;84f7   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;84fa
	ld de,00020h		;84fb   ; un renglon de la pantalla
	add hl,de			;84fe
	pop bc			;84ff
	djnz hueco_para_el_numero		;8500
	ret			;8502
cambio_de_nivel:		; Las rayas de colores, mientras dura
	ld ix,0c2cah		;8503   ; lo que falta del cambio de nivel
	ld a,(ix+000h)		;8507
	or a			;850a
	ret z			;850b
	ld (0c287h),a		;850c   ; el fondo del tono de los ruidos
	ld a,(0c2c4h)		;850f   ; cuenta cuadros
	and 007h		;8512   ; ¿justo en una casilla?
	cp 004h		;8514
	ret nz			;8516
	dec (ix+000h)		;8517
	jr nz,rayas_de_colores		;851a
	ld bc,00602h		;851c   ; otra vez la pantalla del juego
	call 00047h		;851f   ; BIOS WRTVDP - Writes data in the VDP-register
	ret			;8522
rayas_de_colores:
	ld hl,021f8h		;8523   ; los colores de los caracteres, tercio 1
	call cambia_los_colores		;8526
	ld hl,029f8h		;8529   ; los colores de los caracteres, tercio 2
	call cambia_los_colores		;852c
	ld hl,031f8h		;852f   ; los colores de los caracteres, tercio 3
	call cambia_los_colores		;8532
	ld bc,00102h		;8535   ; la otra pantalla
	call 00047h		;8538   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,0e201h		;853b
	call 00047h		;853e   ; BIOS WRTVDP - Writes data in the VDP-register
	ld hl,09067h		;8541   ; musica de nivel nuevo
	ld (0c2bfh),hl		;8544   ; la musica que suena en la voz B
	ret			;8547
cambia_los_colores:
	ld b,00ah		;8548
otro_color:
	push bc			;854a
	ld (0c2aah),hl		;854b   ; para guardar HL
	ld hl,0c2a8h		;854e   ; que bicho toca, o donde sale
	dec (hl)			;8551   ; que bicho toca, o donde sale
	ld a,(hl)			;8552   ; que bicho toca, o donde sale
	bit 0,b		;8553
	jr nz,que_se_vea		;8555
	cpl			;8557
que_se_vea:
	and 00fh		;8558
	cp 002h		;855a
	jr nc,ocho_lineas_de_ese_color		;855c
	ld a,00fh		;855e
ocho_lineas_de_ese_color:
	ld hl,(0c2aah)		;8560   ; para guardar HL
	push hl			;8563
	ld bc,00008h		;8564
	call 00056h		;8567   ; BIOS FILVRM - Fills VRAM with value
	pop hl			;856a
	ld de,00008h		;856b
	add hl,de			;856e
	pop bc			;856f
	djnz otro_color		;8570
	ret			;8572
lee_los_mandos:		; Los dos a la vez, y el teclado
	ld ix,0c2cdh		;8573   ; el boton 1 o la tecla
	xor a			;8577
	call 000d8h		;8578   ; BIOS GTTRIG - Returns current trigger status
	and 040h		;857b
	ld (ix+000h),a		;857d
	ld a,001h		;8580   ; el boton de la palanca 1
	call 000d8h		;8582   ; BIOS GTTRIG - Returns current trigger status
	and 040h		;8585
	ld (ix+001h),a		;8587
	call 0009ch		;858a   ; BIOS CHSNS - Tests the status of the keyboard buffer
	jr z,ninguna_tecla		;858d
	call 0009fh		;858f   ; BIOS CHGET - One character input (waiting)
	ld c,00ah		;8592
	cp 00dh		;8594   ; INTRO
	jr z,apunta_la_palanca		;8596
	ld c,00bh		;8598
	cp 018h		;859a   ; SELECT
	jr z,apunta_la_palanca		;859c
	ld c,000h		;859e
	cp 01bh		;85a0   ; ESC
	jr z,apunta_la_palanca		;85a2
ninguna_tecla:
	ld c,00fh		;85a4
apunta_la_palanca:
	ld a,c			;85a6
	or (ix+000h)		;85a7
	ld (ix+000h),a		;85aa
	xor a			;85ad
	call 000d5h		;85ae   ; BIOS GTSTCK - Returns the joystick status
	push af			;85b1
	ld a,001h		;85b2
	call 000d5h		;85b4   ; BIOS GTSTCK - Returns the joystick status
	pop de			;85b7
	or d			;85b8
	ld hl,085deh		;85b9   ; direcciones de la palanca
	ld c,a			;85bc
	ld b,000h		;85bd
	add hl,bc			;85bf
	ld l,(hl)			;85c0
	ld a,r		;85c1
	srl a		;85c3   ; entre 2
	and 00fh		;85c5
	ld iy,0c2c7h		;85c7   ; distinto de cero, la demostracion
	bit 0,(iy+000h)		;85cb   ; en la demostracion, al azar
	jr nz,apuntalo		;85cf
	ld a,(ix+000h)		;85d1
	and 040h		;85d4
	or l			;85d6
apuntalo:
	or (ix+001h)		;85d7
	ld (ix+001h),a		;85da
	ret			;85dd

; ----------------------------------------------------------------------
; DATOS direcciones_de_la_palanca: Cada una, con un bit por lado
;   0x85de..0x85e7  (9 bytes)
DATA_direcciones_de_la_palanca:
	defb 000h,001h,003h,002h,006h,004h,00ch,008h,009h	; 85de  .........

; ======================================================================
; CODIGO 0x85e7..0x904b  (2660 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== LA NAVE =====
; ----------------------------------------------------------------------
mueve_la_nave:
	ld a,(0c2b7h)		;85e7   ; la columna de la nave; 15, en el centro
	cp 00fh		;85ea   ; solo cambia de calle desde el centro
	jr nz,mira_los_lados		;85ec
	ld hl,0c2bdh		;85ee   ; lo que falta para poder cambiar de calle
	dec (hl)			;85f1   ; lo que falta para poder cambiar de calle
	ret nz			;85f2
	ld a,(0c2c7h)		;85f3   ; distinto de cero, la demostracion
	or a			;85f6   ; ¿es la demostracion?
	ld (hl),002h		;85f7   ; lo que falta para poder cambiar de calle
	jr nz,mira_arriba_y_abajo		;85f9
	ld (hl),004h		;85fb
mira_arriba_y_abajo:
	xor a			;85fd
	ld (0c2bch),a		;85fe   ; ha cogido un premio, y de que lado
	ld hl,0c288h		;8601   ; en que calle esta la nave, de 1 a 7
	ld a,(0c2ceh)		;8604   ; la palanca y el boton 2
	bit 0,a		;8607
	jr nz,sube_de_calle		;8609
	bit 2,a		;860b
	jr nz,baja_de_calle		;860d
mira_los_lados:
	ld a,(0c2ceh)		;860f   ; la palanca y el boton 2
	bit 3,a		;8612
	ld c,0ffh		;8614
	jr nz,se_vuelve		;8616
	bit 1,a		;8618
	ld c,000h		;861a
	jr z,dispara		;861c
se_vuelve:
	ld a,c			;861e
	ld (0c28bh),a		;861f   ; 0, mira a la derecha; FFh, a la izquierda
	jr entra_en_la_calle		;8622   ; Solo si hay un premio
dispara:
	ld a,(0c2c7h)		;8624   ; distinto de cero, la demostracion
	or a			;8627   ; ¿es la demostracion?
	jr nz,sale_un_disparo		;8628   ; Uno por calle
	ld a,(0c2ceh)		;862a   ; la palanca y el boton 2
	bit 6,a		;862d
	ret z			;862f
sale_un_disparo:		; Uno por calle
	ld a,(0c2b7h)		;8630   ; la columna de la nave; 15, en el centro
	cp 00fh		;8633   ; ¿en el centro?
	ret nz			;8635
	ld a,(0c288h)		;8636   ; en que calle esta la nave, de 1 a 7
	ld e,a			;8639
	call que_hay_en_la_calle_E		;863a   ; HL, la casilla de esa calle
	cp 008h		;863d   ; con un premio sin abrir, no
	ret z			;863f
	sla e		;8640
	sla e		;8642
	ld hl,0c203h		;8644   ; el record, en decimal empaquetado
	add hl,de			;8647
	ld a,(hl)			;8648   ; el record, en decimal empaquetado
	or a			;8649   ; ya hay uno en esta calle
	ret nz			;864a
	push hl			;864b
	pop ix		;864c
	ld (ix+002h),00fh		;864e   ; su dibujo
	ld a,014h		;8652
	ld (0c2beh),a		;8654   ; el tono del disparo
	ld a,(0c28bh)		;8657   ; 0, mira a la derecha; FFh, a la izquierda
	or a			;865a   ; ¿mira a la derecha?
	ld (hl),078h		;865b   ; hacia un lado
	ret nz			;865d
	ld (hl),07ch		;865e   ; o hacia el otro
	ret			;8660
sube_de_calle:
	ld a,(hl)			;8661
	cp 001h		;8662
	ret z			;8664
	dec (hl)			;8665   ; una calle mas arriba
	ld de,0ffa0h		;8666   ; tres renglones
	jr ya_ha_cambiado		;8669
baja_de_calle:
	ld a,(hl)			;866b
	cp 007h		;866c
	ret nc			;866e
	inc (hl)			;866f
	ld de,00060h		;8670   ; tres renglones
ya_ha_cambiado:
	xor a			;8673
	ld (0c2b0h),a		;8674   ; FFh, lleva demasiado rato quieto
	ld (0c28ch),a		;8677   ; cuanto lleva sin moverse
	ld (0c2d1h),a		;867a   ; 80h, lleva mucho sin tocar nada: pantalla apagada
	call borra_la_nave		;867d   ; de donde estaba
	ld hl,0905ch		;8680   ; ruido de cambiar de calle
	ld (0c2bfh),hl		;8683   ; la musica que suena en la voz B
	ld hl,(0c289h)		;8686   ; donde se pinta la nave
	add hl,de			;8689
	ld (0c289h),hl		;868a   ; donde se pinta la nave
	ld (0c2bah),hl		;868d   ; donde esta el centro de la calle
entra_en_la_calle:		; Solo si hay un premio
	ld hl,(0c289h)		;8690   ; donde se pinta la nave
	ld a,(0c2b7h)		;8693   ; la columna de la nave; 15, en el centro
	cp 00fh		;8696   ; ¿en el centro?
	jr nz,anda_por_la_calle		;8698
	ld a,(0c288h)		;869a   ; en que calle esta la nave, de 1 a 7
	ld e,a			;869d
	ld d,000h		;869e
	ld ix,0c29dh		;86a0   ; por cada calle: que hay en ella; F6h, nada
	add ix,de		;86a4   ; la siguiente
	ld a,(ix+000h)		;86a6
	cp 008h		;86a9
	jr z,anda_por_la_calle		;86ab
	cp 007h		;86ad
	jr nz,pinta_la_nave		;86af
	ld a,(0c2bch)		;86b1   ; ha cogido un premio, y de que lado
	or a			;86b4   ; ¿acaba de coger un premio?
	jr z,pinta_la_nave		;86b5
anda_por_la_calle:
	ld a,(0c2c7h)		;86b7   ; distinto de cero, la demostracion
	or a			;86ba   ; ¿es la demostracion?
	jr nz,pinta_la_nave		;86bb
	ld ix,0c2b7h		;86bd   ; la columna de la nave; 15, en el centro
	ld a,(0c2ceh)		;86c1   ; la palanca y el boton 2
	bit 3,a		;86c4
	jr nz,hacia_la_izquierda		;86c6
	bit 1,a		;86c8
	jr z,pinta_la_nave		;86ca
	ld a,(0c2b9h)		;86cc   ; hasta donde puede ir hacia la derecha
	cp (ix+000h)		;86cf
	jr z,pinta_la_nave		;86d2
	inc (ix+000h)		;86d4
	inc hl			;86d7
	jr pinta_la_nave		;86d8
hacia_la_izquierda:
	ld a,(0c2b8h)		;86da   ; hasta donde puede ir hacia la izquierda
	cp (ix+000h)		;86dd
	jr z,pinta_la_nave		;86e0
	dec (ix+000h)		;86e2
	dec hl			;86e5
pinta_la_nave:
	call borra_la_nave		;86e6   ; de donde estaba
	ld (0c289h),hl		;86e9   ; donde se pinta la nave
	ld ix,0959fh		;86ec   ; nave
	ld a,(0c28bh)		;86f0   ; 0, mira a la derecha; FFh, a la izquierda
	or a			;86f3   ; ¿mira a la derecha?
	jr z,mirando_a_ese_lado		;86f4
	ld ix,095a3h		;86f6
mirando_a_ese_lado:
	call pinta_cuatro_caracteres		;86fa   ; IX, cuales
	jp dispara		;86fd
mueve_los_disparos:
	ld b,007h		;8700
	ld ix,0c207h		;8702   ; los sprites: los siete disparos, y tres por cada bicho
	ld iy,0c29eh		;8706   ; por cada calle: que hay en ella; F6h, nada
	ld hl,0c223h		;870a   ; los sprites: los siete disparos, y tres por cada bicho
otro_disparo:
	ld a,(ix+000h)		;870d   ; su linea
	or a			;8710
	jr z,el_siguiente		;8711
	ld a,(iy+000h)		;8713
	cp 00ah		;8716
	jr nz,segun_el_lado		;8718
	ld a,(ix+000h)		;871a   ; su linea
	srl a		;871d   ; entre ocho
	srl a		;871f
	srl a		;8721
	ld c,(hl)			;8723
	srl c		;8724   ; de puntos a caracteres
	srl c		;8726   ; de puntos a caracteres
	srl c		;8728   ; de puntos a caracteres
	cp c			;872a
	jr z,se_ha_salido		;872b
segun_el_lado:
	ld a,(ix+000h)		;872d   ; su linea
	cp 07ah		;8730
	jr c,hacia_la_izquierda_2		;8732
	add a,007h		;8734   ; siete puntos
	cp 0ebh		;8736
	jr c,apunta_donde_esta		;8738
	jr se_ha_salido		;873a
hacia_la_izquierda_2:
	sub 007h		;873c
	cp 014h		;873e
	jr nc,apunta_donde_esta		;8740
se_ha_salido:
	xor a			;8742
	ld (ix+002h),a		;8743   ; su dibujo
apunta_donde_esta:
	ld (ix+000h),a		;8746   ; su linea
el_siguiente:
	ld de,00004h		;8749   ; cuatro bytes: un sprite
	add ix,de		;874c   ; la siguiente
	ld de,0000ch		;874e   ; doce bytes: tres sprites
	add hl,de			;8751
	inc iy		;8752
	djnz otro_disparo		;8754
	ld a,(0c2c7h)		;8756   ; distinto de cero, la demostracion
	or a			;8759   ; ¿es la demostracion?
	ret nz			;875a
	ld hl,0c2beh		;875b   ; el tono del disparo
	ld a,(hl)			;875e   ; el tono del disparo
	or a			;875f
	ret z			;8760
	inc (hl)			;8761   ; el tono del disparo
	ld ix,0c080h		;8762   ; la mesa del sonido. No se lee
	ld a,(hl)			;8766   ; el tono del disparo
	cp 028h		;8767
	jr nz,su_ruido		;8769
	xor a			;876b
	ld (hl),a			;876c
	ld (ix+004h),a		;876d
	ret			;8770
su_ruido:
	call por_dieciseis		;8771   ; A, en DE
	ld (ix+003h),e		;8774   ; su color
	ld a,d			;8777
	or 0c0h		;8778
	ld (ix+004h),a		;877a
	ret			;877d
borra_la_nave:
	push de			;877e
	push hl			;877f
	push bc			;8780
	ld de,(0c289h)		;8781   ; donde se pinta la nave
	push de			;8785
	ld bc,00002h		;8786
	ld hl,090f7h		;8789   ; fondo del cambio de nivel 2
	call 0005ch		;878c   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop de			;878f
	ld hl,00020h		;8790
	add hl,de			;8793
	ex de,hl			;8794
	ld hl,090f7h		;8795   ; fondo del cambio de nivel 2
	ld bc,00002h		;8798
	call 0005ch		;879b   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;879e
	pop hl			;879f
	pop de			;87a0
	ret			;87a1
pinta_cuatro_caracteres:		; IX, cuales
	push de			;87a2
	push hl			;87a3
	push bc			;87a4
	push ix		;87a5
	pop hl			;87a7
	ld de,(0c289h)		;87a8   ; donde se pinta la nave
	push de			;87ac
	ld bc,00002h		;87ad
	call 0005ch		;87b0   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ex de,hl			;87b3
	pop de			;87b4
	push hl			;87b5
	ld hl,00020h		;87b6
	add hl,de			;87b9
	ex de,hl			;87ba
	pop hl			;87bb
	ld bc,00002h		;87bc
	call 0005ch		;87bf   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop bc			;87c2
	pop hl			;87c3
	pop de			;87c4
	ret			;87c5

; ----------------------------------------------------------------------
; ===== QUE SALE Y POR DONDE =====
; ----------------------------------------------------------------------
sale_otro_bicho:
	ld a,(0c2bch)		;87c6   ; ha cogido un premio, y de que lado
	or a			;87c9   ; ¿acaba de coger un premio?
	ld hl,0c2a8h		;87ca   ; que bicho toca, o donde sale
	jr nz,ha_cogido_un_premio		;87cd   ; Sale el 7, al que no se le puede dar, por la calle de la nave. Tambien si lleva rato quieta
	ld hl,0c2a7h		;87cf   ; el azar
	xor a			;87d2
	rld		;87d3   ; del azar salen la clase y la calle
	ld (0c2a9h),a		;87d5   ; en que calle sale
	rld		;87d8
	ld (0c2a8h),a		;87da   ; que bicho toca, o donde sale
	rld		;87dd
	ld hl,0c2a8h		;87df   ; que bicho toca, o donde sale
	ld a,(0c2c8h)		;87e2   ; los bichos que faltan para pasar de nivel
	or a			;87e5   ; ¿faltan bichos?
	ret z			;87e6
	ld a,(0c2b0h)		;87e7   ; FFh, lleva demasiado rato quieto
	or a			;87ea   ; ¿lleva rato quieto?
	ld a,(hl)			;87eb   ; que bicho toca, o donde sale
	jr z,elige_la_clase		;87ec
ha_cogido_un_premio:		; Sale el 7, al que no se le puede dar, por la calle de la nave. Tambien si lleva rato quieta
	ld (hl),007h		;87ee
	ld a,(0c288h)		;87f0   ; en que calle esta la nave, de 1 a 7
	inc hl			;87f3
	jr de_1_a_7		;87f4
elige_la_clase:
	and 007h		;87f6   ; ¿justo en una casilla?
	cp 007h		;87f8
	jr nz,y_la_calle		;87fa
	ld a,00bh		;87fc   ; el 7 no sale al azar: en su lugar, un hueco que no se ve
y_la_calle:
	ld (hl),a			;87fe
	inc hl			;87ff
	ld a,(hl)			;8800
de_1_a_7:
	and 007h		;8801   ; ¿justo en una casilla?
	jr nz,si_esta_libre		;8803
	inc a			;8805
si_esta_libre:
	ld (hl),a			;8806
	ld e,a			;8807
	ld d,000h		;8808
	ld ix,0c29dh		;880a   ; por cada calle: que hay en ella; F6h, nada
	add ix,de		;880e   ; la siguiente
	ld a,(ix+000h)		;8810
	cp 0f6h		;8813   ; ¿calle vacia?
	ret nz			;8815
	ld hl,0c2aeh		;8816   ; los bichos que hay a la vez
	ld a,(0c2b1h)		;8819   ; los bichos que puede haber a la vez
	cp (hl)			;881c   ; los bichos que hay a la vez
	ret z			;881d
	inc (hl)			;881e   ; los bichos que hay a la vez
	call velocidad_de_la_calle		;881f   ; HL, donde se apunta
	push hl			;8822
	ld a,(0c2a8h)		;8823   ; que bicho toca, o donde sale
	ld e,a			;8826
	ld d,000h		;8827
	ld a,(0c2afh)		;8829   ; el nivel, de 1 a 9
	cp 006h		;882c   ; ¿del sexto en adelante?
	ld hl,09082h		;882e   ; velocidades hasta el nivel 5
	jr c,su_velocidad		;8831
	ld hl,0908ch		;8833   ; velocidades desde el 6
su_velocidad:
	add hl,de			;8836
	ld a,(hl)			;8837
	pop hl			;8838
	ld (hl),a			;8839
	ld a,(0c2a9h)		;883a   ; en que calle sale
	ld b,a			;883d
	call sprites_de_la_calle_B		;883e   ; HL, los tres suyos
	ld a,(0c2a8h)		;8841   ; que bicho toca, o donde sale
	ld (ix+000h),a		;8844
	or a			;8847
	ld de,09137h		;8848   ; dibujos y colores de cada bicho
	jr z,pon_sus_dibujos		;884b
	cp 001h		;884d
	ld de,09149h		;884f
	jr z,pon_sus_dibujos		;8852
	cp 002h		;8854
	ld de,0914fh		;8856
	jr z,pon_sus_dibujos		;8859
	cp 003h		;885b
	ld de,09155h		;885d
	jr z,pon_sus_dibujos		;8860
	cp 004h		;8862
	ld de,0917fh		;8864
	jr z,pon_sus_dibujos		;8867
	cp 005h		;8869
	ld de,09173h		;886b
	jr z,pon_sus_dibujos		;886e
	cp 006h		;8870
	ld de,09167h		;8872
	jr z,pon_sus_dibujos		;8875
	cp 00bh		;8877
	ld de,09191h		;8879
	jr z,pon_sus_dibujos		;887c
	push af			;887e
	ld a,(0c2bch)		;887f   ; ha cogido un premio, y de que lado
	or a			;8882   ; ¿acaba de coger un premio?
	jr nz,dibujo_del_que_queda		;8883
	ld de,0905fh		;8885   ; ruido del que sale
	ld (0c2bfh),de		;8888   ; la musica que suena en la voz B
dibujo_del_que_queda:
	pop af			;888c
	ld de,09185h		;888d
pon_sus_dibujos:
	ld (0c2a8h),a		;8890   ; que bicho toca, o donde sale
	ld ix,0c28dh		;8893   ; por cada calle: 0, hacia la izquierda; FFh, hacia la derecha
	ld a,(0c2a9h)		;8897   ; en que calle sale
	ld c,a			;889a
	ld b,000h		;889b
	add ix,bc		;889d
	ld a,(0c2bch)		;889f   ; ha cogido un premio, y de que lado
	or a			;88a2   ; ¿acaba de coger un premio?
	jr nz,de_que_lado		;88a3
	ld a,(0c2a7h)		;88a5   ; el azar
de_que_lado:
	bit 7,a		;88a8
	ld (ix+000h),000h		;88aa
	ld a,0dch		;88ae   ; por la derecha
	jr nz,pon_sus_tres_sprites		;88b0
	ld a,(0c2a8h)		;88b2   ; que bicho toca, o donde sale
	cp 005h		;88b5
	jr z,los_que_miran		;88b7
	cp 006h		;88b9
	jr nz,por_la_izquierda		;88bb
los_que_miran:
	ld bc,00006h		;88bd
	ex de,hl			;88c0
	add hl,bc			;88c1
	ex de,hl			;88c2
por_la_izquierda:
	ld (ix+000h),0ffh		;88c3
	ld a,014h		;88c7
pon_sus_tres_sprites:
	ld b,a			;88c9
	ld a,(0c2a8h)		;88ca   ; que bicho toca, o donde sale
	cp 005h		;88cd
	ld a,b			;88cf
	jr nz,a_donde_toca		;88d0
	push hl			;88d2
	ld hl,09073h		;88d3   ; ruido de la flecha que viene
	ld (0c2c2h),hl		;88d6   ; el ruido que suena
	pop hl			;88d9
a_donde_toca:
	ld (0c2a8h),a		;88da   ; que bicho toca, o donde sale
	ld b,003h		;88dd
	push hl			;88df
	pop ix		;88e0
	ex de,hl			;88e2
	ld de,00004h		;88e3   ; cuatro bytes: un sprite
otro_sprite:
	ld a,(0c2a8h)		;88e6   ; que bicho toca, o donde sale
	ld (ix+001h),a		;88e9   ; su columna
	ld a,(hl)			;88ec
	ld (ix+002h),a		;88ed   ; su dibujo
	inc hl			;88f0
	ld a,(hl)			;88f1
	ld (ix+003h),a		;88f2   ; su color
	inc hl			;88f5
	add ix,de		;88f6   ; la siguiente
	djnz otro_sprite		;88f8
	ret			;88fa
sale_un_premio:
	ld hl,0c2b1h		;88fb   ; los bichos que puede haber a la vez
	ld a,(0c2aeh)		;88fe   ; los bichos que hay a la vez
	cp (hl)			;8901   ; los bichos que puede haber a la vez
	ret z			;8902
	ld a,(0c2c4h)		;8903   ; cuenta cuadros
	cp 03ch		;8906   ; solo al principio de cada 256 cuadros
	ret nc			;8908
	ld a,(0c2b6h)		;8909   ; lo que falta para que el premio se eche a rodar
	or a			;890c   ; ¿hay premio?
	ret nz			;890d
	ld a,(0c2c6h)		;890e   ; lo que queda del premio por sumar
	or a			;8911   ; ¿queda premio?
	ret nz			;8912
	ld a,(0c2b7h)		;8913   ; la columna de la nave; 15, en el centro
	cp 00fh		;8916   ; ¿en el centro?
	ret nz			;8918
	ld a,(0c2a6h)		;8919   ; el azar
	and 007h		;891c   ; ¿justo en una casilla?
	ret z			;891e
	ld b,a			;891f
	call que_hay_en_la_calle_B		;8920   ; HL, la casilla de esa calle
	cp 0f6h		;8923   ; ¿calle vacia?
	ret nz			;8925
	ld a,b			;8926
	ld (0c2a5h),a		;8927   ; en que calle hay un premio por abrir
	ld (hl),008h		;892a   ; una caja, todavia cerrada
	ld hl,0c2aeh		;892c   ; los bichos que hay a la vez
	inc (hl)			;892f   ; los bichos que hay a la vez
	call velocidad_de_la_calle		;8930   ; HL, donde se apunta
	ld (hl),000h		;8933
	call hacia_donde_va_la_calle		;8935   ; 0, hacia la izquierda
	ld a,r		;8938
	bit 3,a		;893a   ; a un lado o al otro
	ld (hl),000h		;893c
	ld c,0dch		;893e
	jr nz,pon_la_caja		;8940
	ld (hl),0ffh		;8942
	ld c,014h		;8944
pon_la_caja:
	call sprites_de_la_calle_B		;8946   ; HL, los tres suyos
	ld a,096h		;8949   ; 150 cuadros
	ld (0c2b6h),a		;894b   ; lo que falta para que el premio se eche a rodar
	ld a,002h		;894e
	ld (0c2b8h),a		;8950   ; hasta donde puede ir hacia la izquierda
	ld a,01bh		;8953
	ld (0c2b9h),a		;8955   ; hasta donde puede ir hacia la derecha
	ld a,c			;8958
	ld de,0913dh		;8959
	jp pon_sus_tres_sprites		;895c
se_abre_el_premio:		; Si nadie lo ha cogido, se convierte en la bala que rebota
	ld a,(0c2a5h)		;895f   ; en que calle hay un premio por abrir
	or a			;8962   ; ¿hay una caja?
	ret z			;8963
	ld hl,0c2b6h		;8964   ; lo que falta para que el premio se eche a rodar
	dec (hl)			;8967   ; lo que falta para que el premio se eche a rodar
	ret nz			;8968
	ld b,a			;8969
	call que_hay_en_la_calle_B		;896a   ; HL, la casilla de esa calle
	cp 008h		;896d
	ret nz			;896f
	inc (hl)			;8970
	call velocidad_de_la_calle		;8971   ; HL, donde se apunta
	ld (hl),007h		;8974
	xor a			;8976
	ld (0c2a5h),a		;8977   ; en que calle hay un premio por abrir
	call hacia_donde_va_la_calle		;897a   ; 0, hacia la izquierda
	ld a,0dch		;897d
	jr z,su_dibujo		;897f
	ld a,014h		;8981
su_dibujo:
	call sprites_de_la_calle_B		;8983   ; HL, los tres suyos
	ld de,09143h		;8986
	jp pon_sus_tres_sprites		;8989

; ----------------------------------------------------------------------
; ===== LOS BICHOS =====
; ----------------------------------------------------------------------
mueve_los_bichos:
	ld hl,0c29ch		;898c   ; por cada calle: lo deprisa que va
	ld iy,0c294h		;898f   ; por cada calle: 0, hacia la izquierda; FFh, hacia la derecha
	ld ix,0c272h		;8993   ; los sprites: los siete disparos, y tres por cada bicho
	ld b,007h		;8997
otra_calle_2:
	ld c,003h		;8999
otro_de_los_tres:
	ld a,(ix+001h)		;899b   ; su columna
	cp 0f6h		;899e   ; ¿calle vacia?
	jp z,sprite_siguiente		;89a0
	push hl			;89a3
	call que_hay_en_la_calle_B		;89a4   ; HL, la casilla de esa calle
	or a			;89a7
	jr z,los_lentos		;89a8   ; Solo se mueven uno de cada cuatro cuadros
	cp 003h		;89aa
	jr z,los_lentos		;89ac   ; Solo se mueven uno de cada cuatro cuadros
	cp 002h		;89ae
	jr z,el_mas_lento		;89b0
	pop hl			;89b2
	jr avanza		;89b3
los_lentos:		; Solo se mueven uno de cada cuatro cuadros
	ld a,(0c2c4h)		;89b5   ; cuenta cuadros
	and 003h		;89b8
	cp 002h		;89ba
esta_vez_no:
	pop hl			;89bc
	jr z,avanza		;89bd
	jr sprite_siguiente		;89bf
el_mas_lento:
	ld a,(0c2c4h)		;89c1   ; cuenta cuadros
	and 007h		;89c4   ; ¿justo en una casilla?
	cp 004h		;89c6
	jr esta_vez_no		;89c8
avanza:
	ld a,(iy+000h)		;89ca
	or a			;89cd
	ld a,(ix+001h)		;89ce   ; su columna
	jr nz,hacia_la_derecha		;89d1
	sub (hl)			;89d3
	cp 014h		;89d4   ; el final de la calle
	jr c,llega_al_final		;89d6
	ld (ix+001h),a		;89d8   ; su columna
	jr sprite_siguiente		;89db
hacia_la_derecha:
	add a,(hl)			;89dd
	cp 0dch		;89de
	jr nc,llega_al_final		;89e0
	ld (ix+001h),a		;89e2   ; su columna
	jr sprite_siguiente		;89e5
llega_al_final:
	push hl			;89e7
	call que_hay_en_la_calle_B		;89e8   ; HL, la casilla de esa calle
	ld a,(0c2b2h)		;89eb   ; FFh, la nave ha explotado
	or a			;89ee   ; ¿ha explotado?
	jr nz,desaparece		;89ef
	ld a,(hl)			;89f1
	cp 005h		;89f2   ; la flecha se vuelve tanque
	jp z,la_flecha_se_vuelve_tanque		;89f4
	cp 085h		;89f7   ; y el tanque da la vuelta
	jp z,la_flecha_se_vuelve_tanque		;89f9
	cp 009h		;89fc   ; la bala rebota
	jp z,la_bala_rebota		;89fe
desaparece:
	ld (hl),0f6h		;8a01
	ld (ix+001h),0f6h		;8a03   ; su columna
	ld (ix+003h),000h		;8a07   ; su color
	ld a,c			;8a0b
	cp 001h		;8a0c
	jr nz,el_siguiente_2		;8a0e
	ld hl,0c2aeh		;8a10   ; los bichos que hay a la vez
	dec (hl)			;8a13   ; los bichos que hay a la vez
el_siguiente_2:
	pop hl			;8a14
sprite_siguiente:
	ld de,0fffch		;8a15   ; el sprite de antes
	add ix,de		;8a18   ; la siguiente
	dec c			;8a1a
	jp nz,otro_de_los_tres		;8a1b
mira_si_choca_con_la_nave:		; En la misma calle y a la misma altura
	ld a,(0c288h)		;8a1e   ; en que calle esta la nave, de 1 a 7
	cp b			;8a21
	jr nz,calle_siguiente		;8a22
	ld a,(ix+006h)		;8a24   ; el dibujo del segundo sprite
	cp 018h		;8a27
	jr z,calle_siguiente		;8a29
	ld a,(0c2c7h)		;8a2b   ; distinto de cero, la demostracion
	or a			;8a2e   ; ¿es la demostracion?
	jr nz,calle_siguiente		;8a2f
	ld c,(ix+005h)		;8a31   ; la columna del segundo
	srl c		;8a34   ; de puntos a caracteres
	srl c		;8a36   ; de puntos a caracteres
	srl c		;8a38   ; de puntos a caracteres
	push hl			;8a3a
	call que_hay_en_la_calle_B		;8a3b   ; HL, la casilla de esa calle
	pop hl			;8a3e
	cp 008h		;8a3f
	ld a,(0c2b7h)		;8a41   ; la columna de la nave; 15, en el centro
	jr z,mira_a_los_lados		;8a44
	cp c			;8a46
	call z,choca		;8a47
	dec a			;8a4a
	cp c			;8a4b
	call z,choca		;8a4c
mira_a_los_lados:
	dec a			;8a4f
	cp c			;8a50
	call z,choca		;8a51
	ld a,(0c2b7h)		;8a54   ; la columna de la nave; 15, en el centro
	inc a			;8a57
	cp c			;8a58
	call z,choca		;8a59
calle_siguiente:
	dec hl			;8a5c
	dec iy		;8a5d
	dec b			;8a5f
	jp nz,otra_calle_2		;8a60
	ret			;8a63
choca:
	push hl			;8a64
	push de			;8a65
	push ix		;8a66
	ld a,(0c2b2h)		;8a68   ; FFh, la nave ha explotado
	or a			;8a6b   ; ¿ha explotado?
	jr nz,ya_esta		;8a6c
	call que_hay_en_la_calle_B		;8a6e   ; HL, la casilla de esa calle
	cp 008h		;8a71   ; era un premio
	ld (hl),0f6h		;8a73
	jr z,quitalo		;8a75
	ld hl,0c2b2h		;8a77   ; FFh, la nave ha explotado
	ld (hl),0ffh		;8a7a   ; FFh, la nave ha explotado
	inc hl			;8a7c
	ld (hl),006h		;8a7d
	inc hl			;8a7f
	ld (hl),005h		;8a80
	ld a,046h		;8a82   ; y si no, explota
	ld (0c2b3h),a		;8a84   ; el tono de la explosion
quitalo:
	ld c,003h		;8a87
	ld de,0fffch		;8a89   ; el sprite de antes
otro_sprite_2:
	ld (ix+00dh),0f6h		;8a8c
	ld (ix+00fh),000h		;8a90
	add ix,de		;8a94   ; la siguiente
	dec c			;8a96
	jr nz,otro_sprite_2		;8a97
	ld hl,0c2aeh		;8a99   ; los bichos que hay a la vez
	dec (hl)			;8a9c   ; los bichos que hay a la vez
	ld a,(0c2b7h)		;8a9d   ; la columna de la nave; 15, en el centro
	cp 01ah		;8aa0   ; ¿al final de la derecha?
	jr nz,por_el_otro_lado		;8aa2
	ld a,00fh		;8aa4
	ld (0c2b8h),a		;8aa6   ; hasta donde puede ir hacia la izquierda
	ld a,07fh		;8aa9
	jr premio_cogido		;8aab   ; 800 puntos, de diez en diez
por_el_otro_lado:
	cp 003h		;8aad
	jr nz,ya_esta		;8aaf
	ld a,00fh		;8ab1
	ld (0c2b9h),a		;8ab3   ; hasta donde puede ir hacia la derecha
	ld a,0ffh		;8ab6
premio_cogido:		; 800 puntos, de diez en diez
	ld (0c2bch),a		;8ab8   ; ha cogido un premio, y de que lado
	ld a,051h		;8abb
	ld (0c2c6h),a		;8abd   ; lo que queda del premio por sumar
	xor a			;8ac0
	ld (0c2b6h),a		;8ac1   ; lo que falta para que el premio se eche a rodar
	ld (0c2a5h),a		;8ac4   ; en que calle hay un premio por abrir
	call uno_menos		;8ac7   ; Para pasar de nivel
ya_esta:
	pop ix		;8aca
	pop de			;8acc
	pop hl			;8acd
	ret			;8ace
mira_los_disparos:		; Cada uno, con el bicho de su calle
	ld b,001h		;8acf
	ld ix,0c206h		;8ad1   ; los sprites: los siete disparos, y tres por cada bicho
	ld iy,0c222h		;8ad5   ; los sprites: los siete disparos, y tres por cada bicho
otra_calle_3:
	call que_hay_en_la_calle_B		;8ad9   ; HL, la casilla de esa calle
	ld (0c2aah),hl		;8adc   ; para guardar HL
	cp 0f6h		;8adf   ; ¿calle vacia?
	jp z,calle_siguiente_2		;8ae1
	cp 007h		;8ae4
	jp z,calle_siguiente_2		;8ae6
	cp 008h		;8ae9
	jp z,calle_siguiente_2		;8aeb
	cp 00ah		;8aee
	jp z,calle_siguiente_2		;8af0
	cp 00bh		;8af3
	jp z,calle_siguiente_2		;8af5
	ld a,(ix+001h)		;8af8   ; su columna
	srl a		;8afb   ; entre 8
	srl a		;8afd
	srl a		;8aff
	ld c,(iy+001h)		;8b01   ; su columna
	srl c		;8b04   ; de puntos a caracteres
	srl c		;8b06   ; de puntos a caracteres
	srl c		;8b08   ; de puntos a caracteres
	dec a			;8b0a
	cp c			;8b0b   ; estan juntos?
	jr z,le_ha_dado		;8b0c
	inc a			;8b0e
	cp c			;8b0f
	jr z,le_ha_dado		;8b10
	inc a			;8b12
	cp c			;8b13
	jp nz,calle_siguiente_2		;8b14
le_ha_dado:
	ld a,(hl)			;8b17
	cp 085h		;8b18   ; el tanque solo cae por detras
	jr nz,cae		;8b1a
	ld a,(ix+001h)		;8b1c   ; su columna
	cp 07fh		;8b1f
	jr c,tanque_de_cara		;8b21
	ld a,(iy+001h)		;8b23   ; su columna
	cp 07fh		;8b26
	jp c,calle_siguiente_2		;8b28
	call hacia_donde_va_la_calle		;8b2b   ; 0, hacia la izquierda
	jr nz,cae		;8b2e
	call velocidad_de_la_calle		;8b30   ; HL, donde se apunta
	sla a		;8b33
	sla a		;8b35
	add a,(hl)			;8b37
	add a,(iy+001h)		;8b38   ; su columna
	cp 0f0h		;8b3b
	jp nc,calle_siguiente_2		;8b3d
	jr el_tanque_retrocede		;8b40
tanque_de_cara:
	ld a,(iy+001h)		;8b42   ; su columna
	cp 07fh		;8b45
	jp nc,calle_siguiente_2		;8b47
	call hacia_donde_va_la_calle		;8b4a   ; 0, hacia la izquierda
	jr z,cae		;8b4d
	call velocidad_de_la_calle		;8b4f   ; HL, donde se apunta
	sla a		;8b52
	sla a		;8b54
	add a,(hl)			;8b56
	neg		;8b57   ; cambia de signo
	add a,(iy+001h)		;8b59   ; su columna
	cp 014h		;8b5c
	jp c,calle_siguiente_2		;8b5e
el_tanque_retrocede:
	ld (iy+001h),a		;8b61   ; su columna
	ld (iy+005h),a		;8b64   ; la columna del segundo
	ld (iy+009h),a		;8b67
	ld (ix+001h),000h		;8b6a   ; su columna
	ld (ix+003h),000h		;8b6e   ; su color
	jr calle_siguiente_2		;8b72
cae:
	ld a,(ix+001h)		;8b74   ; su columna
	cp 019h		;8b77
	jr c,calle_siguiente_2		;8b79
	cp 0ebh		;8b7b
	jr nc,calle_siguiente_2		;8b7d
	call uno_menos		;8b7f   ; Para pasar de nivel
	ld (ix+001h),000h		;8b82   ; su columna
	ld (ix+003h),000h		;8b86   ; su color
	ld hl,0c28dh		;8b8a   ; por cada calle: 0, hacia la izquierda; FFh, hacia la derecha
	add hl,de			;8b8d
	ld a,(iy+001h)		;8b8e   ; su columna
	cp 07fh		;8b91
	ld (hl),000h		;8b93   ; por cada calle: 0, hacia la izquierda; FFh, hacia la derecha
	jr c,su_explosion		;8b95
	ld (hl),0ffh		;8b97   ; por cada calle: 0, hacia la izquierda; FFh, hacia la derecha
su_explosion:
	ld hl,0c295h		;8b99   ; por cada calle: lo deprisa que va
	add hl,de			;8b9c
	ld (hl),002h		;8b9d   ; por cada calle: lo deprisa que va
	push ix		;8b9f
	push bc			;8ba1
	push iy		;8ba2
	pop hl			;8ba4
	ld de,0918bh		;8ba5
	call pon_sus_tres_sprites		;8ba8
	ld hl,(0c2aah)		;8bab   ; para guardar HL
	ld a,(0c2c7h)		;8bae   ; distinto de cero, la demostracion
	or a			;8bb1   ; ¿es la demostracion?
	jr nz,deja_la_explosion		;8bb2
	ld a,(hl)			;8bb4
	cp 085h		;8bb5
	ld c,050h		;8bb7   ; 50 puntos
	jr z,suma_lo_suyo		;8bb9
	or a			;8bbb
	ld c,020h		;8bbc   ; 20
	jr z,suma_lo_suyo		;8bbe
	cp 001h		;8bc0
	ld c,040h		;8bc2   ; 40
	jr z,suma_lo_suyo		;8bc4
	cp 002h		;8bc6
	ld c,010h		;8bc8   ; 10
	jr z,suma_lo_suyo		;8bca
	cp 003h		;8bcc
	ld c,060h		;8bce   ; 60
	jr z,suma_lo_suyo		;8bd0
	cp 004h		;8bd2
	ld c,030h		;8bd4   ; 30
	jr z,suma_lo_suyo		;8bd6
	cp 006h		;8bd8
	ld c,070h		;8bda   ; 70
	jr z,suma_lo_suyo		;8bdc
	cp 009h		;8bde
	jr z,vale_cien		;8be0
	cp 005h		;8be2
	jr nz,deja_la_explosion		;8be4
vale_cien:
	call suma_cien		;8be6
	jr deja_la_explosion		;8be9
suma_lo_suyo:
	call suma_puntos		;8beb   ; C, cuantos, en decimal
deja_la_explosion:
	ld (hl),00ah		;8bee
	pop bc			;8bf0
	pop ix		;8bf1
calle_siguiente_2:
	ld de,00004h		;8bf3   ; cuatro bytes: un sprite
	add ix,de		;8bf6   ; la siguiente
	ld de,0000ch		;8bf8   ; doce bytes: tres sprites
	add iy,de		;8bfb
	inc b			;8bfd
	ld a,b			;8bfe
	cp 008h		;8bff
	jp nz,otra_calle_3		;8c01
	ret			;8c04
elige_nivel:		; SELECT: cada vez, uno mas
	ld hl,0c2cbh		;8c05   ; 80h, ya ha pulsado elegir nivel
	bit 7,(hl)		;8c08   ; 80h, ya ha pulsado elegir nivel
	jr z,acaba_de_pulsarlo		;8c0a
	ld a,(0c2cdh)		;8c0c   ; el boton 1 o la tecla
	cp 00bh		;8c0f   ; ¿SELECT?
	ret z			;8c11
	res 7,(hl)		;8c12   ; 80h, ya ha pulsado elegir nivel
	ret			;8c14
acaba_de_pulsarlo:
	ld a,(0c2cdh)		;8c15   ; el boton 1 o la tecla
	cp 00bh		;8c18   ; ¿SELECT?
	ret nz			;8c1a
	set 7,(hl)		;8c1b
	xor a			;8c1d
	ld (0c2d2h),a		;8c1e   ; el nivel elegido
a_la_demostracion:
	xor a			;8c21
	ld (0c2adh),a		;8c22   ; los niveles que lleva
	ld (0c2c1h),a		;8c25   ; FFh, se acabo la partida
	cpl			;8c28
	ld (0c2c7h),a		;8c29   ; distinto de cero, la demostracion
	ld hl,00000h		;8c2c   ; nada
	ld (0c2c4h),hl		;8c2f   ; cuenta cuadros
	call vacia_las_calles		;8c32   ; todo fuera
	ld hl,0c2afh		;8c35   ; el nivel, de 1 a 9
	inc (hl)			;8c38   ; el nivel, de 1 a 9
	ld a,(hl)			;8c39   ; el nivel, de 1 a 9
	cp 00ah		;8c3a
	jr c,carga_el_nivel		;8c3c   ; Cuantos a la vez y cuantos hay que matar
	ld (hl),001h		;8c3e   ; el nivel, de 1 a 9
carga_el_nivel:		; Cuantos a la vez y cuantos hay que matar
	ld e,(hl)			;8c40   ; el nivel, de 1 a 9
	ld d,000h		;8c41
	ld hl,090a0h		;8c43   ; cuantos a la vez
	add hl,de			;8c46
	ld a,(hl)			;8c47
	ld (0c2b1h),a		;8c48   ; los bichos que puede haber a la vez
	ld hl,090aah		;8c4b   ; cuantos hay que matar
	add hl,de			;8c4e
	ld a,(hl)			;8c4f
	ld (0c2c8h),a		;8c50   ; los bichos que faltan para pasar de nivel
nave_al_centro:
	call borra_la_nave		;8c53   ; de donde estaba
	ld a,00fh		;8c56
	ld (0c2b7h),a		;8c58   ; la columna de la nave; 15, en el centro
	ld hl,(0c2bah)		;8c5b   ; donde esta el centro de la calle
	ld (0c289h),hl		;8c5e   ; donde se pinta la nave
	ld ix,0959fh		;8c61   ; nave
	ld a,(0c28bh)		;8c65   ; 0, mira a la derecha; FFh, a la izquierda
	or a			;8c68   ; ¿mira a la derecha?
	jr z,pintala		;8c69
	ld ix,095a3h		;8c6b
pintala:
	call pinta_cuatro_caracteres		;8c6f   ; IX, cuales
	ret			;8c72
uno_menos:		; Para pasar de nivel
	ld a,(0c2c7h)		;8c73   ; distinto de cero, la demostracion
	or a			;8c76   ; ¿es la demostracion?
	ret nz			;8c77
	ld hl,0c2c8h		;8c78   ; los bichos que faltan para pasar de nivel
	ld a,(hl)			;8c7b   ; los bichos que faltan para pasar de nivel
	or a			;8c7c
	ret z			;8c7d
	dec (hl)			;8c7e   ; los bichos que faltan para pasar de nivel
	ret			;8c7f
mira_si_acaba_el_nivel:		; Cuando no faltan y las calles estan vacias
	ld a,(0c286h)		;8c80   ; 1, pasa de nivel en cuanto pueda
	or a			;8c83   ; ¿pasa ya?
	jr nz,pon_el_numero		;8c84
	ld a,(0c2c8h)		;8c86   ; los bichos que faltan para pasar de nivel
	or a			;8c89   ; ¿faltan bichos?
	ret nz			;8c8a
	ld a,(0c2b7h)		;8c8b   ; la columna de la nave; 15, en el centro
	cp 00fh		;8c8e   ; ¿en el centro?
	ret nz			;8c90
	ld a,(0c2c6h)		;8c91   ; lo que queda del premio por sumar
	or a			;8c94   ; ¿queda premio?
	ret nz			;8c95
	ld b,007h		;8c96
	ld hl,0c29eh		;8c98   ; por cada calle: que hay en ella; F6h, nada
otra_calle_4:
	ld a,(hl)			;8c9b   ; por cada calle: que hay en ella; F6h, nada
	cp 00bh		;8c9c
	jr z,vacia		;8c9e
	cp 0f6h		;8ca0   ; ¿calle vacia?
	ret nz			;8ca2
vacia:
	inc hl			;8ca3   ; las siete
	djnz otra_calle_4		;8ca4
	ld hl,0c2adh		;8ca6   ; los niveles que lleva
	inc (hl)			;8ca9   ; los niveles que lleva
	ld hl,0c2c9h		;8caa   ; las naves que quedan
	ld a,(hl)			;8cad   ; las naves que quedan
	cp 009h		;8cae
	jr z,nivel_siguiente		;8cb0
	inc (hl)			;8cb2   ; una nave de regalo
nivel_siguiente:
	ld hl,0c2afh		;8cb3   ; el nivel, de 1 a 9
	ld a,(hl)			;8cb6   ; el nivel, de 1 a 9
	cp 009h		;8cb7
	jr nz,sube		;8cb9
	ld ix,0c2d0h		;8cbb   ; cuantas vueltas quedan al nivel 9; empieza en cero
	dec (ix+000h)		;8cbf
	jr nz,cargalo		;8cc2
	ld (ix+000h),004h		;8cc4
	ld (hl),005h		;8cc8   ; y uno mas: al 6. La cuenta empieza en cero, asi que la primera vez son 256 vueltas, y no 4
sube:
	inc (hl)			;8cca
cargalo:
	call carga_el_nivel		;8ccb   ; Cuantos a la vez y cuantos hay que matar
	ld bc,0a201h		;8cce
	call 00047h		;8cd1   ; BIOS WRTVDP - Writes data in the VDP-register
	call color_de_las_paredes		;8cd4   ; Cada nivel, un color
pon_el_numero:
	ld hl,0c2afh		;8cd7   ; el nivel, de 1 a 9
	ld de,00570h		;8cda
	ld bc,00001h		;8cdd
	call 0005ch		;8ce0   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld a,010h		;8ce3
	ld (0c2cah),a		;8ce5   ; lo que falta del cambio de nivel
	xor a			;8ce8
	ld (0c2b2h),a		;8ce9   ; FFh, la nave ha explotado
	ld (0c286h),a		;8cec   ; 1, pasa de nivel en cuanto pueda
	ld (0c2b0h),a		;8cef   ; FFh, lleva demasiado rato quieto
	ld (0c28ch),a		;8cf2   ; cuanto lleva sin moverse
	call vacia_las_calles		;8cf5   ; todo fuera
	ret			;8cf8
suma_puntos:		; C, cuantos, en decimal
	push hl			;8cf9
	ld hl,0c202h		;8cfa   ; los puntos, en decimal empaquetado
	ld a,(hl)			;8cfd   ; los puntos, en decimal empaquetado
	add a,c			;8cfe
	daa			;8cff   ; en decimal
	ld (hl),a			;8d00   ; los puntos, en decimal empaquetado
	dec hl			;8d01
	ld a,(hl)			;8d02
	adc a,000h		;8d03
	daa			;8d05   ; en decimal
	ld (hl),a			;8d06
	dec hl			;8d07
	ld a,(hl)			;8d08
	adc a,000h		;8d09
	daa			;8d0b   ; en decimal
	ld (hl),a			;8d0c
	pop hl			;8d0d
	ret			;8d0e
suma_cien:
	push hl			;8d0f
	ld hl,0c201h		;8d10   ; los puntos, en decimal empaquetado
	ld a,(hl)			;8d13   ; los puntos, en decimal empaquetado
	add a,001h		;8d14
	daa			;8d16   ; en decimal
	ld (hl),a			;8d17   ; los puntos, en decimal empaquetado
	dec hl			;8d18
	ld a,(hl)			;8d19
	adc a,000h		;8d1a
	daa			;8d1c   ; en decimal
	ld (hl),a			;8d1d
	pop hl			;8d1e
	ret			;8d1f
suma_el_premio:		; Ochenta veces diez, con ruido
	ld ix,0c080h		;8d20   ; la mesa del sonido. No se lee
	dec (hl)			;8d24
	jr nz,otros_diez		;8d25
	ld (ix+018h),000h		;8d27   ; voz C: tono, parte gruesa, y volumen
	ret			;8d2b
otros_diez:
	ld c,010h		;8d2c
	call suma_puntos		;8d2e   ; C, cuantos, en decimal
	ld a,(hl)			;8d31
	and 003h		;8d32
	rlca			;8d34   ; los bits altos, abajo
	rlca			;8d35
	call por_dieciseis		;8d36   ; A, en DE
	ld a,e			;8d39
	or 006h		;8d3a
	ld (ix+017h),a		;8d3c   ; voz C: tono, parte fina
	ld a,d			;8d3f
	or 0c0h		;8d40
	ld (ix+018h),a		;8d42   ; voz C: tono, parte gruesa, y volumen
	ret			;8d45
toca_la_musica:		; Un byte por cuadro, hasta FEh
	ld ix,0c080h		;8d46   ; la mesa del sonido. No se lee
	ld a,(hl)			;8d4a
	cp 0feh		;8d4b
	jr z,se_acabo		;8d4d
	push hl			;8d4f
	inc hl			;8d50
	ld (0c2bfh),hl		;8d51   ; la musica que suena en la voz B
	pop hl			;8d54
	ld a,(0c2cah)		;8d55   ; lo que falta del cambio de nivel
	or a			;8d58   ; ¿cambiando de nivel?
	ld a,(hl)			;8d59
	jr z,mas_agudo_segun_el_nivel		;8d5a
	ld a,(0c2afh)		;8d5c   ; el nivel, de 1 a 9
	sla a		;8d5f
	sla a		;8d61
	ld c,a			;8d63
	ld a,(hl)			;8d64
	sub c			;8d65
mas_agudo_segun_el_nivel:
	call por_dieciseis		;8d66   ; A, en DE
	ld a,(0c287h)		;8d69   ; el fondo del tono de los ruidos
	or e			;8d6c
	ld (ix+00dh),a		;8d6d   ; voz B: tono, parte fina
	ld a,d			;8d70
	or 0a0h		;8d71
	ld (ix+00eh),a		;8d73   ; voz B: tono, parte gruesa, y volumen
	ret			;8d76
se_acabo:
	ld hl,00000h		;8d77   ; nada
	ld (0c2bfh),hl		;8d7a   ; la musica que suena en la voz B
	ld (ix+00eh),000h		;8d7d   ; voz B: tono, parte gruesa, y volumen
	ret			;8d81
la_flecha_se_vuelve_tanque:
	cp 005h		;8d82
	jr nz,con_sus_dibujos		;8d84
	push hl			;8d86
	ld hl,0904bh		;8d87   ; ruido de la flecha
	ld (0c2bfh),hl		;8d8a   ; la musica que suena en la voz B
	pop hl			;8d8d
con_sus_dibujos:
	call al_otro_lado		;8d8e
	push bc			;8d91
	ld (hl),085h		;8d92
	ld b,003h		;8d94
	ld de,0fffch		;8d96   ; el sprite de antes
	ld hl,0915bh		;8d99
	ld a,(iy+000h)		;8d9c
	or a			;8d9f
	jr z,otro_de_sus_sprites		;8da0
	ld hl,09161h		;8da2
otro_de_sus_sprites:
	ld a,(0c2a8h)		;8da5   ; que bicho toca, o donde sale
	ld (ix+001h),a		;8da8   ; su columna
	ld a,(hl)			;8dab
	ld (ix+002h),a		;8dac   ; su dibujo
	inc hl			;8daf
	ld a,(hl)			;8db0
	ld (ix+003h),a		;8db1   ; su color
	inc hl			;8db4
	add ix,de		;8db5   ; la siguiente
	djnz otro_de_sus_sprites		;8db7
	pop bc			;8db9
	pop hl			;8dba
	jp mira_si_choca_con_la_nave		;8dbb   ; En la misma calle y a la misma altura
la_bala_rebota:
	call al_otro_lado		;8dbe
	ld hl,09058h		;8dc1   ; ruido del rebote
	ld (0c2bfh),hl		;8dc4   ; la musica que suena en la voz B
	push bc			;8dc7
	ld b,003h		;8dc8
	ld de,0fffch		;8dca   ; el sprite de antes
	ld a,(0c2a8h)		;8dcd   ; que bicho toca, o donde sale
otro_de_los_suyos:
	ld (ix+001h),a		;8dd0   ; su columna
	add ix,de		;8dd3   ; la siguiente
	djnz otro_de_los_suyos		;8dd5
	pop bc			;8dd7
	pop hl			;8dd8
	jp mira_si_choca_con_la_nave		;8dd9   ; En la misma calle y a la misma altura
al_otro_lado:
	ld a,(iy+000h)		;8ddc
	or a			;8ddf
	ld (iy+000h),0ffh		;8de0
	ld a,014h		;8de4   ; desde la izquierda
	jr z,por_ahi		;8de6
	ld (iy+000h),000h		;8de8
	ld a,0dch		;8dec   ; o desde la derecha
por_ahi:
	ld (0c2a8h),a		;8dee   ; que bicho toca, o donde sale
	ret			;8df1
cambia_de_postura:		; Cada ocho cuadros, una de las dos
	ld a,(0c2c4h)		;8df2   ; cuenta cuadros
	and 007h		;8df5   ; ¿justo en una casilla?
	cp 007h		;8df7
	ret nz			;8df9
	ld b,a			;8dfa
	ld ix,0c222h		;8dfb   ; los sprites: los siete disparos, y tres por cada bicho
	ld iy,0c28eh		;8dff   ; por cada calle: 0, hacia la izquierda; FFh, hacia la derecha
	ld hl,0c29eh		;8e03   ; por cada calle: que hay en ella; F6h, nada
	ld a,(0c2c4h)		;8e06   ; cuenta cuadros
	bit 3,a		;8e09
	jr nz,segunda_postura		;8e0b
primera_postura:
	ld a,(hl)			;8e0d   ; que hay en la calle
	or a			;8e0e
	ld c,050h		;8e0f
	jr z,ponla		;8e11
	cp 001h		;8e13   ; este son dos sprites
	ld c,058h		;8e15
	jr z,ponla		;8e17
	cp 002h		;8e19
	ld c,070h		;8e1b
	jr z,ponla		;8e1d
	cp 003h		;8e1f
	ld c,038h		;8e21
	jr z,ponla		;8e23
	cp 004h		;8e25
	ld c,0a4h		;8e27
	jr z,ponla		;8e29
	cp 007h		;8e2b   ; el que persigue a la nave
	ld c,004h		;8e2d
	jr z,ponla		;8e2f
	cp 008h		;8e31   ; la caja
	ld c,0b4h		;8e33
	jr z,ponla		;8e35
	cp 00ah		;8e37   ; la explosion
	ld c,0c4h		;8e39
	jr z,ponla		;8e3b
	cp 085h		;8e3d   ; el tanque
	ld c,030h		;8e3f
	jr z,ponla		;8e41
	cp 006h		;8e43   ; el que mira a un lado o al otro
	jr nz,al_siguiente		;8e45
	ld a,(iy+000h)		;8e47
	or a			;8e4a
	ld c,088h		;8e4b
	jr nz,ponla		;8e4d
	ld c,094h		;8e4f
ponla:
	ld (ix+006h),c		;8e51   ; el dibujo del segundo sprite
	ld a,(hl)			;8e54
	cp 001h		;8e55   ; este son dos sprites
	jr nz,tambien_la_caja		;8e57
	ld (ix+002h),060h		;8e59   ; su dibujo
tambien_la_caja:
	cp 008h		;8e5d
	jr nz,y_la_explosion		;8e5f
	ld (ix+002h),0b0h		;8e61   ; su dibujo
y_la_explosion:
	cp 00ah		;8e65
	jr nz,al_siguiente		;8e67
	ld (ix+002h),0c0h		;8e69   ; su dibujo
al_siguiente:
	ld de,0000ch		;8e6d   ; doce bytes: tres sprites
	add ix,de		;8e70   ; la siguiente
	inc iy		;8e72
	inc hl			;8e74
	djnz primera_postura		;8e75
	ret			;8e77
segunda_postura:
	ld a,(hl)			;8e78   ; que hay en la calle
	or a			;8e79
	ld c,054h		;8e7a
	jr z,ponla_2		;8e7c
	cp 001h		;8e7e
	ld c,05ch		;8e80
	jr z,ponla_2		;8e82
	cp 002h		;8e84
	ld c,074h		;8e86
	jr z,ponla_2		;8e88
	cp 003h		;8e8a
	ld c,03ch		;8e8c
	jr z,ponla_2		;8e8e
	cp 004h		;8e90
	ld c,0a0h		;8e92
	jr z,ponla_2		;8e94
	cp 007h		;8e96   ; el que persigue a la nave
	ld c,00ch		;8e98
	jr z,ponla_2		;8e9a
	cp 008h		;8e9c   ; la caja
	ld c,0bch		;8e9e
	jr z,ponla_2		;8ea0
	cp 00ah		;8ea2   ; la explosion
	ld c,0cch		;8ea4
	jr z,ponla_2		;8ea6
	cp 085h		;8ea8   ; el tanque
	ld c,034h		;8eaa
	jr z,ponla_2		;8eac
	cp 006h		;8eae
	jr nz,al_siguiente_2		;8eb0
	ld a,(iy+000h)		;8eb2
	or a			;8eb5
	ld c,08ch		;8eb6
	jr nz,ponla_2		;8eb8
	ld c,098h		;8eba
ponla_2:
	ld (ix+006h),c		;8ebc   ; el dibujo del segundo sprite
	cp 001h		;8ebf
	jr nz,tambien_la_caja_2		;8ec1
	ld (ix+002h),064h		;8ec3   ; su dibujo
tambien_la_caja_2:
	cp 008h		;8ec7
	jr nz,y_la_explosion_2		;8ec9
	ld (ix+002h),0b8h		;8ecb   ; su dibujo
y_la_explosion_2:
	cp 00ah		;8ecf
	jr nz,al_siguiente_2		;8ed1
	ld (ix+002h),0c8h		;8ed3   ; su dibujo
al_siguiente_2:
	ld de,0000ch		;8ed7   ; doce bytes: tres sprites
	add ix,de		;8eda   ; la siguiente
	inc iy		;8edc
	inc hl			;8ede
	djnz segunda_postura		;8edf
	ret			;8ee1
explota_la_nave:		; Cinco tamanos, hacia fuera y hacia dentro
	ld a,(0c2c4h)		;8ee2   ; cuenta cuadros
	and 007h		;8ee5   ; ¿justo en una casilla?
	cp 004h		;8ee7
	jp nz,ruido_de_la_explosion		;8ee9
	ld a,(0c2b4h)		;8eec   ; por que dibujo va la explosion
	dec a			;8eef
	ld hl,095c7h		;8ef0
	jr z,hacia_que_lado		;8ef3
	dec a			;8ef5
	ld hl,095bfh		;8ef6
	jr z,hacia_que_lado		;8ef9
	dec a			;8efb
	ld hl,095b7h		;8efc
	jr z,hacia_que_lado		;8eff
	dec a			;8f01
	ld hl,095afh		;8f02
	jr z,hacia_que_lado		;8f05
	ld hl,095a7h		;8f07   ; explosion
hacia_que_lado:
	ld a,(0c28bh)		;8f0a   ; 0, mira a la derecha; FFh, a la izquierda
	or a			;8f0d   ; ¿mira a la derecha?
	jr z,pinta_ese		;8f0e
	ld de,00004h		;8f10   ; cuatro bytes: un sprite
	add hl,de			;8f13
pinta_ese:
	push hl			;8f14
	pop ix		;8f15
	call pinta_cuatro_caracteres		;8f17   ; IX, cuales
	ld hl,0c2b4h		;8f1a   ; por que dibujo va la explosion
	ld a,(0c2b5h)		;8f1d   ; FFh, la explosion se encoge
	or a			;8f20   ; ¿ya se encoge?
	jr nz,crece		;8f21
	dec (hl)			;8f23   ; por que dibujo va la explosion
	ret nz			;8f24
	inc (hl)			;8f25   ; por que dibujo va la explosion
	ld a,0ffh		;8f26
	ld (0c2b5h),a		;8f28   ; FFh, la explosion se encoge
	ld a,018h		;8f2b
	ld (0c2cfh),a		;8f2d   ; lo que falta para otro paso del final
	ret			;8f30
crece:
	ld a,(hl)			;8f31
	cp 006h		;8f32
	jr z,otra_nave		;8f34
	inc (hl)			;8f36
	ret			;8f37
otra_nave:
	call nave_al_centro		;8f38
	xor a			;8f3b
	ld (0c08eh),a		;8f3c   ; la voz B: tono, parte gruesa, y el volumen
	ld (0c2b2h),a		;8f3f   ; FFh, la nave ha explotado
	ld (0c2b5h),a		;8f42   ; FFh, la explosion se encoge
	ld (0c2b0h),a		;8f45   ; FFh, lleva demasiado rato quieto
	ld (0c28ch),a		;8f48   ; cuanto lleva sin moverse
	ld (0c2bch),a		;8f4b   ; ha cogido un premio, y de que lado
	ld hl,0c2c9h		;8f4e   ; las naves que quedan
	dec (hl)			;8f51   ; las naves que quedan
	ld a,(hl)			;8f52   ; las naves que quedan
	cp 0ffh		;8f53   ; no quedan
	ret nz			;8f55
	ld (0c2c1h),a		;8f56   ; FFh, se acabo la partida
	xor a			;8f59
	ld (ruido_de_la_explosion),a		;8f5a   ; escribe en el propio programa: en un cartucho no hace nada, en una copia en RAM lo estropea
	ld hl,00000h		;8f5d   ; nada
	ld (0c2c4h),hl		;8f60   ; cuenta cuadros
	jp calla		;8f63
ruido_de_la_explosion:
	ld a,(0c2b5h)		;8f66   ; FFh, la explosion se encoge
	or a			;8f69   ; ¿ya se encoge?
	ld hl,0c2b3h		;8f6a   ; el tono de la explosion
	jr nz,baja_el_tono		;8f6d
	inc (hl)			;8f6f   ; el tono de la explosion
	jr apunta_el_tono		;8f70
baja_el_tono:
	dec (hl)			;8f72   ; el tono de la explosion
apunta_el_tono:
	ld a,(hl)			;8f73   ; el tono de la explosion
	call por_dieciseis		;8f74   ; A, en DE
	ld ix,0c080h		;8f77   ; la mesa del sonido. No se lee
	ld a,e			;8f7b
	or 005h		;8f7c
	ld (ix+00dh),a		;8f7e   ; voz B: tono, parte fina
	ld a,d			;8f81
	or 0c0h		;8f82
	ld (ix+00eh),a		;8f84   ; voz B: tono, parte gruesa, y volumen
	ret			;8f87
toca_el_ruido:
	ld ix,0c080h		;8f88   ; la mesa del sonido. No se lee
	ld a,(hl)			;8f8c
	cp 0feh		;8f8d
	jr z,se_acabo_el_ruido		;8f8f
	push hl			;8f91
	inc hl			;8f92
	ld (0c2c2h),hl		;8f93   ; el ruido que suena
	pop hl			;8f96
	ld a,(hl)			;8f97
	and 01fh		;8f98
	ld (ix+022h),a		;8f9a   ; el periodo del ruido
	ld (ix+004h),0c0h		;8f9d   ; voz A: tono, parte gruesa, y volumen
	ret			;8fa1
se_acabo_el_ruido:
	ld hl,00000h		;8fa2   ; nada
	ld (0c2c2h),hl		;8fa5   ; el ruido que suena
	ld (ix+004h),000h		;8fa8   ; voz A: tono, parte gruesa, y volumen
	ret			;8fac
que_hay_en_la_calle_B:
	ld e,b			;8fad
que_hay_en_la_calle_E:
	ld d,000h		;8fae
	ld hl,0c29dh		;8fb0   ; por cada calle: que hay en ella; F6h, nada
	add hl,de			;8fb3
	ld a,(hl)			;8fb4   ; por cada calle: que hay en ella; F6h, nada
	ret			;8fb5
hacia_donde_va_la_calle:
	ld hl,0c28dh		;8fb6   ; por cada calle: 0, hacia la izquierda; FFh, hacia la derecha
	add hl,de			;8fb9
	ld a,(hl)			;8fba   ; por cada calle: 0, hacia la izquierda; FFh, hacia la derecha
	or a			;8fbb
	ret			;8fbc
velocidad_de_la_calle:
	ld hl,0c295h		;8fbd   ; por cada calle: lo deprisa que va
	add hl,de			;8fc0
	ld a,(hl)			;8fc1   ; por cada calle: lo deprisa que va
	ret			;8fc2
sprites_de_la_calle_B:
	ld de,0000ch		;8fc3   ; doce bytes: tres sprites
	ld hl,0c216h		;8fc6   ; los sprites: los siete disparos, y tres por cada bicho
otra_calle_5:
	add hl,de			;8fc9
	djnz otra_calle_5		;8fca
	ret			;8fcc
prepara_el_video:		; SCREEN 2, con la pantalla apagada
	ld bc,00200h		;8fcd   ; registro 0 del chip de video
	call 00047h		;8fd0   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,00602h		;8fd3   ; registro 2 del chip de video
	call 00047h		;8fd6   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,0ff03h		;8fd9
	call 00047h		;8fdc   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,00304h		;8fdf   ; registro 4 del chip de video
	call 00047h		;8fe2   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,03605h		;8fe5
	call 00047h		;8fe8   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,00706h		;8feb   ; registro 6 del chip de video
	call 00047h		;8fee   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,00007h		;8ff1   ; registro 7 del chip de video
	call 00047h		;8ff4   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,08001h		;8ff7
	jp 00047h		;8ffa   ; BIOS WRTVDP - Writes data in the VDP-register
por_dieciseis:		; A, en DE
	ld b,004h		;8ffd
	and 07fh		;8fff
	ld e,a			;9001
	ld d,000h		;9002
otra_vez:
	sla e		;9004   ; por dos, cuatro veces
	rl d		;9006
	djnz otra_vez		;9008
	ret			;900a
azar_y_reloj:		; Un registro que da vueltas, de dieciseis bits
	ld hl,(0c2a6h)		;900b   ; el azar
	bit 7,h		;900e
	jr z,otro_caso		;9010
	bit 0,h		;9012
	jr z,mete_un_uno		;9014
	jr mete_un_cero		;9016
otro_caso:
	bit 0,h		;9018
	jr z,mete_un_cero		;901a
mete_un_uno:
	scf			;901c
	jr da_la_vuelta		;901d
mete_un_cero:
	or a			;901f
da_la_vuelta:
	rl l		;9020
	rl h		;9022
	ld (0c2a6h),hl		;9024   ; el azar
	ld hl,(0c2c4h)		;9027   ; cuenta cuadros
	inc hl			;902a
	ld (0c2c4h),hl		;902b   ; cuenta cuadros
	ld a,l			;902e   ; cada 256 cuadros
	or a			;902f
	jr nz,lleva_mucho_quieto		;9030
	ld hl,0c2d1h		;9032   ; 80h, lleva mucho sin tocar nada: pantalla apagada
	bit 7,(hl)		;9035   ; 80h, lleva mucho sin tocar nada: pantalla apagada
	jr nz,lleva_mucho_quieto		;9037
	inc (hl)			;9039   ; 80h, lleva mucho sin tocar nada: pantalla apagada
lleva_mucho_quieto:
	ld a,(0c2b7h)		;903a   ; la columna de la nave; 15, en el centro
	cp 00fh		;903d   ; ¿en el centro?
	ret nz			;903f
	ld hl,0c28ch		;9040   ; cuanto lleva sin moverse
	dec (hl)			;9043   ; cuanto lleva sin moverse
	ret nz			;9044
	ld a,0ffh		;9045
	ld (0c2b0h),a		;9047   ; FFh, lleva demasiado rato quieto
	ret			;904a

; ----------------------------------------------------------------------
; DATOS ruido_de_la_flecha: Cuando se vuelve tanque
;   0x904b..0x9058  (13 bytes)
DATA_ruido_de_la_flecha:
	defb 013h,012h,011h,010h,00fh,00eh,00dh,00ch,00ah,008h,006h,004h,0feh	; 904b  .............

; ----------------------------------------------------------------------
; DATOS ruido_del_rebote
;   0x9058..0x905c  (4 bytes)
DATA_ruido_del_rebote:
	defb 00ah,00bh,00ch,0feh	; 9058

; ----------------------------------------------------------------------
; DATOS ruido_de_cambiar_de_calle
;   0x905c..0x905f  (3 bytes)
DATA_ruido_de_cambiar_de_calle:
	defb 050h,050h,0feh	; 905c

; ----------------------------------------------------------------------
; DATOS ruido_del_que_sale
;   0x905f..0x9067  (8 bytes)
DATA_ruido_del_que_sale:
	defb 01ah,018h,016h,014h,012h,00eh,00ah,0feh	; 905f  ........

; ----------------------------------------------------------------------
; DATOS musica_de_nivel_nuevo
;   0x9067..0x9073  (12 bytes)
DATA_musica_de_nivel_nuevo:
	defb 046h,028h,028h,028h,028h,046h,028h,028h,028h,028h,046h,0feh	; 9067  F((((F((((F.

; ----------------------------------------------------------------------
; DATOS ruido_de_la_flecha_que_viene
;   0x9073..0x9082  (15 bytes)
DATA_ruido_de_la_flecha_que_viene:
	defb 009h,008h,008h,007h,007h,006h,005h,004h,003h,003h,002h,002h,001h,001h,0feh	; 9073  ...............

; ----------------------------------------------------------------------
; DATOS velocidades_hasta_el_nivel_5: De cada clase
;   0x9082..0x908c  (10 bytes)
DATA_velocidades_hasta_el_nivel_5:
	defb 001h,001h,001h,001h,001h,002h,001h,001h,000h,000h	; 9082  ..........

; ----------------------------------------------------------------------
; DATOS velocidades_desde_el_6: De cada clase, y un trozo sin usar
;   0x908c..0x90a0  (20 bytes)
DATA_velocidades_desde_el_6:
	defb 002h,002h,002h,002h,002h,002h,002h,001h,000h,000h,003h,003h,003h,003h,003h,003h	; 908c  ................
	defb 003h,001h,000h,000h	; 909c

; ----------------------------------------------------------------------
; DATOS cuantos_a_la_vez: Por nivel
;   0x90a0..0x90aa  (10 bytes)
DATA_cuantos_a_la_vez:
	defb 000h,003h,004h,005h,006h,007h,007h,007h,007h,007h	; 90a0  ..........

; ----------------------------------------------------------------------
; DATOS cuantos_hay_que_matar: Por nivel: de 25 a 225
;   0x90aa..0x90b4  (10 bytes)
DATA_cuantos_hay_que_matar:
	defb 000h,019h,032h,04bh,064h,07dh,096h,0afh,0c8h,0e1h	; 90aa  ..2Kd}....

; ----------------------------------------------------------------------
; DATOS una_raya: La pared de una calle, con su hueco en medio
;   0x90b4..0x90d0  (28 bytes)
DATA_una_raya:
	defb 012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,013h,00ah,00ah,014h	; 90b4  ................
	defb 012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,012h,012h	; 90c4  ............

; ----------------------------------------------------------------------
; DATOS letrero_de_la_demostracion: Siete caracteres
;   0x90d0..0x90d7  (7 bytes)
DATA_letrero_de_la_demostracion:
	defb 00bh,00ch,00dh,00eh,00fh,010h,011h	; 90d0

; ----------------------------------------------------------------------
; DATOS fondo_del_cambio_de_nivel_1: Las rayas de colores
;   0x90d7..0x90f7  (32 bytes)
DATA_fondo_del_cambio_de_nivel_1:
	defb 00ah,00ah,03fh,03fh,03fh,03fh,03fh,03fh,040h,040h,040h,040h,040h,040h,041h,041h	; 90d7  ..??????@@@@@@AA
	defb 041h,041h,041h,042h,042h,042h,042h,042h,042h,043h,043h,043h,043h,043h,043h,00ah	; 90e7  AAABBBBBBCCCCCC.

; ----------------------------------------------------------------------
; DATOS fondo_del_cambio_de_nivel_2
;   0x90f7..0x9117  (32 bytes)
DATA_fondo_del_cambio_de_nivel_2:
	defb 00ah,00ah,044h,044h,044h,044h,044h,044h,045h,045h,045h,045h,045h,045h,046h,046h	; 90f7  ..DDDDDDEEEEEEFF
	defb 046h,046h,046h,047h,047h,047h,047h,047h,047h,048h,048h,048h,048h,048h,048h,00ah	; 9107  FFFGGGGGGHHHHHH.

; ----------------------------------------------------------------------
; DATOS tabla_de_trozos: Ocho grupos de cuatro. No los lee nadie
;   0x9117..0x9137  (32 bytes)
DATA_tabla_de_trozos:
	defb 027h,091h,080h,0c0h,02bh,091h,08ah,0c0h,02fh,091h,094h,0c0h,033h,091h,09eh,0c0h	; 9117  '...+.../...3...
	defb 040h,000h,0f0h,005h,080h,000h,0f0h,005h,0c0h,000h,0f0h,005h,000h,000h,0f0h,005h	; 9127  @...............

; ----------------------------------------------------------------------
; DATOS dibujos_y_colores_de_cada_bicho: Por cada uno, tres parejas de sprite
;   y color
;   0x9137..0x9197  (96 bytes)
DATA_dibujos_y_colores_de_cada_bicho:
	defb 048h,006h,050h,00fh,04ch,00ch,0b0h,00fh,0b4h,006h,000h,000h,0b8h,00fh,0bch,006h	; 9137  H.P.L...........
	defb 000h,000h,060h,004h,058h,006h,068h,00fh,06ch,00ah,070h,004h,000h,000h,040h,00ch	; 9147  ..`.X.h.l.p...@.
	defb 038h,00fh,044h,00ah,020h,004h,030h,007h,028h,00fh,024h,006h,030h,007h,02ch,00fh	; 9157  8.D. .0.(.$.0.,.
	defb 09ch,005h,088h,009h,000h,000h,090h,005h,094h,009h,000h,000h,078h,00fh,080h,004h	; 9167  ............x...
	defb 000h,000h,07ch,00fh,084h,004h,000h,000h,0a8h,00fh,0a4h,00dh,0ach,006h,008h,004h	; 9177  ..|.............
	defb 004h,00fh,000h,000h,0c0h,00ah,0c4h,00fh,000h,000h,018h,000h,018h,000h,000h,000h	; 9187  ................

; ----------------------------------------------------------------------
; DATOS colores_sueltos: No los lee nadie
;   0x9197..0x91a7  (16 bytes)
DATA_colores_sueltos:
	defb 050h,060h,070h,040h,014h,030h,090h,008h,050h,060h,070h,040h,014h,030h,090h,008h	; 9197  P`p@.0..P`p@.0..

; ----------------------------------------------------------------------
; DATOS colores_de_los_caracteres
;   0x91a7..0x934f  (424 bytes)
DATA_colores_de_los_caracteres:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,040h,040h,040h,040h,040h,040h,040h	; 91a7  ........@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 91b7  @@@@@@@@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 91c7  @@@@@@@@@@@@@@@@
	defb 040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h,040h	; 91d7  @@@@@@@@@@@@@@@@
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 91e7  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,000h,000h,000h,000h,060h,040h,040h,040h	; 91f7  ............`@@@
	defb 000h,000h,000h,000h,000h,000h,000h,040h,0f0h,000h,000h,0f0h,040h,040h,040h,060h	; 9207  .......@....@@@`
	defb 0f0h,000h,000h,0f0h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h	; 9217  ....@..........@
	defb 000h,000h,000h,000h,060h,040h,040h,040h,0f0h,000h,000h,0f0h,040h,000h,000h,000h	; 9227  ....`@@@....@...
	defb 0f0h,000h,000h,0f0h,040h,040h,040h,060h,000h,000h,000h,000h,000h,060h,040h,040h	; 9237  ....@@@`.....`@@
	defb 000h,000h,000h,000h,000h,060h,000h,040h,0f0h,000h,000h,0f0h,040h,040h,060h,000h	; 9247  .....`.@....@@`.
	defb 0f0h,000h,000h,0f0h,040h,000h,060h,000h,000h,000h,000h,000h,000h,000h,060h,040h	; 9257  ....@.`.......`@
	defb 000h,000h,000h,000h,000h,000h,060h,000h,0f0h,000h,000h,0f0h,040h,060h,000h,000h	; 9267  ......`.....@`..
	defb 0f0h,000h,000h,0f0h,000h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,040h	; 9277  .....`.........@
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0f0h,000h,000h,0f0h,040h,000h,000h,000h	; 9287  ............@...
	defb 0f0h,000h,000h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9297  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,040h,0f0h,0f0h,040h,000h,000h,000h,000h	; 92a7  ........@..@....
	defb 000h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,060h,000h,040h	; 92b7  .............`.@
	defb 000h,000h,000h,000h,000h,060h,040h,040h,0f0h,000h,000h,0f0h,040h,000h,060h,000h	; 92c7  .....`@@....@.`.
	defb 0f0h,000h,000h,0f0h,040h,000h,060h,000h,000h,000h,000h,000h,000h,000h,060h,000h	; 92d7  ....@.`.......`.
	defb 000h,000h,000h,000h,000h,000h,060h,040h,0f0h,000h,000h,0f0h,000h,060h,000h,000h	; 92e7  ......`@.....`..
	defb 0f0h,000h,000h,0f0h,040h,060h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 92f7  ....@`..........
	defb 000h,000h,000h,000h,000h,000h,000h,040h,0f0h,000h,000h,0f0h,000h,000h,000h,000h	; 9307  .......@........
	defb 0f0h,000h,000h,0f0h,040h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9317  ....@...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h,0f0h,000h,000h,000h,000h,000h	; 9327  ................
	defb 040h,0f0h,0f0h,040h,000h,000h,000h,000h,060h,040h,040h,0f0h,0f0h,040h,040h,060h	; 9337  @..@....`@@..@@`
	defb 000h,000h,000h,0f0h,0f0h,000h,000h,000h	; 9347  ........

; ----------------------------------------------------------------------
; DATOS ocho_ceros
;   0x934f..0x9357  (8 bytes)
DATA_ocho_ceros:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 934f  ........

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_caracteres: Las cifras, las paredes, la nave y la
;   explosion
;   0x9357..0x9597  (576 bytes)
DATA_dibujos_de_los_caracteres:
	defb 000h,07fh,041h,041h,043h,043h,043h,07fh,000h,004h,004h,004h,00ch,00ch,00ch,00ch	; 9357  ..AACCC.........
	defb 000h,07fh,041h,001h,07fh,060h,060h,07fh,000h,07eh,042h,002h,03fh,003h,043h,07fh	; 9367  ..A..``..~B.?.C.
	defb 000h,042h,042h,042h,07fh,006h,006h,006h,000h,07fh,040h,040h,07fh,003h,043h,07fh	; 9377  .BBB......@@..C.
	defb 000h,07fh,041h,040h,07fh,043h,043h,07fh,000h,03fh,001h,001h,003h,003h,003h,003h	; 9387  ..A@.CC..?......
	defb 000h,03eh,022h,022h,07fh,043h,043h,07fh,000h,07fh,041h,041h,07fh,003h,003h,003h	; 9397  .>"".CC...AA....
	defb 000h,000h,000h,000h,000h,000h,000h,000h,0feh,010h,010h,010h,010h,010h,010h,010h	; 93a7  ................
	defb 082h,082h,082h,082h,082h,082h,044h,038h,0f8h,084h,082h,084h,0f8h,084h,082h,082h	; 93b7  ......D8........
	defb 0c6h,0aah,092h,082h,082h,082h,082h,082h,038h,044h,082h,082h,082h,082h,044h,038h	; 93c7  ........8D....D8
	defb 020h,020h,020h,020h,020h,020h,020h,020h,080h,080h,080h,080h,080h,080h,080h,0f8h	; 93d7          ........
	defb 000h,000h,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,0f0h,0f0h,000h	; 93e7  ................
	defb 000h,000h,000h,000h,000h,00fh,00fh,000h,000h,000h,000h,000h,0ffh,0f0h,0ffh,0ffh	; 93f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0f0h,0ffh,000h,000h,0ffh,0ffh,0ffh,0f0h,0ffh	; 9407  ................
	defb 0ffh,000h,000h,0ffh,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00fh	; 9417  ................
	defb 000h,000h,000h,000h,0ffh,00fh,0ffh,0ffh,0ffh,000h,000h,0ffh,00fh,000h,000h,000h	; 9427  ................
	defb 0ffh,000h,000h,0ffh,0ffh,0ffh,00fh,0ffh,000h,000h,000h,000h,000h,01fh,01eh,01fh	; 9437  ................
	defb 000h,000h,000h,000h,000h,0e0h,000h,0e0h,01fh,000h,000h,01fh,01fh,01eh,01fh,000h	; 9447  ................
	defb 0ffh,000h,000h,0ffh,0e0h,000h,0e0h,000h,000h,000h,000h,000h,000h,000h,00fh,00fh	; 9457  ................
	defb 000h,000h,000h,000h,000h,000h,0c0h,000h,00fh,000h,000h,00fh,00fh,00fh,000h,000h	; 9467  ................
	defb 0f0h,000h,000h,0f0h,000h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h	; 9477  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,007h,000h,000h,007h,007h,000h,000h,000h	; 9487  ................
	defb 0e0h,000h,000h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9497  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,003h,003h,003h,000h,000h,000h,000h	; 94a7  ................
	defb 000h,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,007h,000h,007h	; 94b7  ................
	defb 000h,000h,000h,000h,000h,0f8h,078h,0f8h,0ffh,000h,000h,0ffh,007h,000h,007h,000h	; 94c7  ......x.........
	defb 0f8h,000h,000h,0f8h,0f8h,078h,0f8h,000h,000h,000h,000h,000h,000h,000h,003h,000h	; 94d7  .....x..........
	defb 000h,000h,000h,000h,000h,000h,0f0h,0f0h,00fh,000h,000h,00fh,000h,003h,000h,000h	; 94e7  ................
	defb 0f0h,000h,000h,0f0h,0f0h,0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 94f7  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0e0h,007h,000h,000h,007h,000h,000h,000h,000h	; 9507  ................
	defb 0e0h,000h,000h,0e0h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9517  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,003h,000h,000h,000h,000h,000h	; 9527  ................
	defb 0c0h,0c0h,0c0h,0c0h,000h,000h,000h,000h,0fch,0f0h,0feh,0ffh,0ffh,0feh,0f0h,0fch	; 9537  ................
	defb 000h,000h,000h,0c0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9547  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9557  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9567  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9577  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9587  ................

; ----------------------------------------------------------------------
; DATOS ocho_ceros_mas
;   0x9597..0x959f  (8 bytes)
DATA_ocho_ceros_mas:
	defb 000h,000h,000h,000h,000h,000h,000h,000h	; 9597  ........

; ----------------------------------------------------------------------
; DATOS nave: Cuatro caracteres, a la derecha y a la izquierda
;   0x959f..0x95a7  (8 bytes)
DATA_nave:
	defb 015h,016h,017h,018h,019h,01ah,01bh,01ch	; 959f  ........

; ----------------------------------------------------------------------
; DATOS explosion: Cinco tamanos, hacia cada lado
;   0x95a7..0x95cf  (40 bytes)
DATA_explosion:
	defb 01dh,01eh,01fh,020h,02dh,02eh,02fh,030h,021h,022h,023h,024h,031h,032h,033h,034h	; 95a7  ... -./0!"#$1234
	defb 025h,026h,027h,028h,035h,036h,037h,038h,029h,02ah,02bh,02ch,039h,03ah,03bh,03ch	; 95b7  %&'(5678)*+,9:;<
	defb 00ah,00ah,00ah,00ah,00ah,00ah,00ah,00ah	; 95c7  ........

; ----------------------------------------------------------------------
; DATOS sprites_al_empezar: Siete disparos y las calles vacias
;   0x95cf..0x964f  (128 bytes)
DATA_sprites_al_empezar:
	defb 011h,000h,000h,000h,029h,000h,000h,000h,041h,000h,000h,000h,059h,000h,000h,000h	; 95cf  ....)...A...Y...
	defb 071h,000h,000h,000h,089h,000h,000h,000h,0a1h,000h,000h,000h,011h,0f6h,000h,000h	; 95df  q...............
	defb 011h,0f6h,000h,000h,011h,0f6h,000h,000h,029h,0f6h,000h,000h,029h,0f6h,000h,000h	; 95ef  ........)...)...
	defb 029h,0f6h,000h,000h,041h,0f6h,000h,000h,041h,0f6h,000h,000h,041h,0f6h,000h,000h	; 95ff  )...A...A...A...
	defb 059h,0f6h,000h,000h,059h,0f6h,000h,000h,059h,0f6h,000h,000h,071h,0f6h,000h,000h	; 960f  Y...Y...Y...q...
	defb 071h,0f6h,000h,000h,071h,0f6h,000h,000h,089h,0f6h,000h,000h,089h,0f6h,000h,000h	; 961f  q...q...........
	defb 089h,0f6h,000h,000h,0a1h,0f6h,000h,000h,0a1h,0f6h,000h,000h,0a1h,0f6h,000h,000h	; 962f  ................
	defb 0d0h,0ffh,000h,000h,0f6h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,000h	; 963f  ................

; ----------------------------------------------------------------------
; DATOS dibujos_de_los_sprites: La copia empieza ocho bytes antes, en 9647
;   0x964f..0x9ca7  (1624 bytes)
DATA_dibujos_de_los_sprites:
	defb 000h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,000h	; 964f  ................
	defb 000h,0ffh,000h,000h,000h,000h,000h,000h,001h,001h,001h,000h,000h,000h,000h,000h	; 965f  ................
	defb 000h,000h,000h,000h,000h,001h,001h,001h,0e0h,080h,080h,000h,000h,000h,000h,000h	; 966f  ................
	defb 000h,000h,000h,000h,000h,080h,080h,0e0h,000h,000h,000h,00fh,03fh,0ffh,000h,000h	; 967f  ............?...
	defb 000h,000h,0ffh,03fh,00fh,000h,000h,000h,000h,000h,000h,0f0h,0fch,0ffh,000h,000h	; 968f  ...?............
	defb 000h,000h,0ffh,0fch,0f0h,000h,000h,000h,007h,001h,001h,000h,000h,000h,000h,000h	; 969f  ................
	defb 000h,000h,000h,000h,000h,001h,001h,007h,080h,080h,080h,000h,000h,000h,000h,000h	; 96af  ................
	defb 000h,000h,000h,000h,000h,080h,080h,080h,000h,000h,003h,00ch,030h,043h,084h,088h	; 96bf  ............0C..
	defb 088h,084h,043h,030h,00ch,003h,000h,000h,000h,000h,0c0h,030h,00ch,0c2h,021h,011h	; 96cf  ..C0.......0..!.
	defb 011h,021h,0c2h,00ch,030h,0c0h,000h,000h,000h,000h,000h,001h,001h,000h,000h,070h	; 96df  .!..0..........p
	defb 070h,000h,000h,001h,001h,000h,000h,000h,000h,000h,000h,080h,080h,000h,000h,00eh	; 96ef  p...............
	defb 00eh,000h,000h,080h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 96ff  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 970f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,004h,008h	; 971f  ................
	defb 008h,004h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,020h,010h	; 972f  .............. .
	defb 010h,020h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,007h	; 973f  . ..............
	defb 000h,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0fah	; 974f  ................
	defb 000h,0fah,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,003h,05fh	; 975f  ..............._
	defb 000h,05fh,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h	; 976f  ._..............
	defb 000h,0e0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h	; 977f  ................
	defb 0fch,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h	; 978f  ................
	defb 01ch,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,000h,000h	; 979f  ................
	defb 038h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,000h,000h	; 97af  8...............
	defb 07fh,000h,000h,080h,000h,000h,000h,000h,000h,07fh,0d5h,0aah,07fh,000h,000h,000h	; 97bf  ................
	defb 000h,000h,000h,000h,07fh,0d5h,0aah,07fh,000h,0feh,055h,0abh,0feh,000h,000h,000h	; 97cf  ..........U.....
	defb 000h,000h,000h,000h,0feh,055h,0abh,0feh,000h,07fh,0aah,0d5h,07fh,000h,000h,000h	; 97df  .....U..........
	defb 000h,000h,000h,000h,07fh,0aah,0d5h,07fh,000h,0feh,0abh,055h,0feh,000h,000h,000h	; 97ef  ...........U....
	defb 000h,000h,000h,000h,0feh,0abh,055h,0feh,0ffh,001h,001h,001h,000h,000h,000h,000h	; 97ff  ......U.........
	defb 000h,000h,000h,000h,001h,001h,001h,0ffh,0feh,000h,000h,000h,000h,000h,000h,000h	; 980f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,0feh,000h,000h,0ffh,001h,003h,00ch,010h,020h	; 981f  ............... 
	defb 020h,010h,00ch,003h,001h,0ffh,000h,000h,000h,000h,0feh,000h,080h,060h,010h,008h	; 982f   ............`..
	defb 008h,010h,060h,080h,000h,0feh,000h,000h,000h,000h,000h,000h,003h,00fh,01fh,020h	; 983f  ..`............ 
	defb 020h,01fh,00fh,003h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,0f0h,008h	; 984f   ...............
	defb 008h,0f0h,0e0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01eh	; 985f  ................
	defb 01eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0f0h	; 986f  ................
	defb 0f0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,060h,018h,006h,000h	; 987f  ............`...
	defb 000h,000h,006h,018h,060h,0ffh,000h,000h,000h,000h,000h,0ffh,006h,018h,060h,000h	; 988f  ....`.........`.
	defb 000h,000h,060h,018h,006h,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h	; 989f  ..`.............
	defb 000h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h	; 98af  ................
	defb 000h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 98bf  ................
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 98cf  ................
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,0e0h,098h,086h,080h	; 98df  ................
	defb 080h,080h,086h,098h,0e0h,080h,000h,000h,000h,000h,000h,001h,003h,019h,061h,001h	; 98ef  ..............a.
	defb 001h,001h,061h,019h,003h,001h,000h,000h,000h,000h,000h,001h,001h,001h,000h,000h	; 98ff  ..a.............
	defb 000h,000h,000h,001h,001h,00fh,000h,000h,000h,000h,000h,0e0h,000h,000h,000h,000h	; 990f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00fh,001h,001h,000h,000h	; 991f  ................
	defb 000h,000h,000h,001h,001h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 992f  ................
	defb 000h,000h,000h,000h,000h,0e0h,000h,000h,000h,000h,000h,000h,000h,000h,007h,01fh	; 993f  ................
	defb 000h,01fh,007h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0f0h	; 994f  ................
	defb 000h,0f0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,006h,018h	; 995f  ................
	defb 000h,018h,006h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,030h	; 996f  ...............0
	defb 000h,030h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 997f  .0..............
	defb 03fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 998f  ?...............
	defb 0f8h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h	; 999f  ................
	defb 000h,000h,000h,000h,0ffh,0ffh,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h	; 99af  ................
	defb 000h,000h,000h,000h,0ffh,0ffh,000h,000h,000h,000h,000h,000h,0aah,000h,055h,000h	; 99bf  ..............U.
	defb 0aah,000h,055h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0aah,000h,055h,000h	; 99cf  ..U...........U.
	defb 0aah,000h,055h,000h,000h,000h,000h,000h,000h,000h,000h,000h,055h,000h,0aah,000h	; 99df  ..U.........U...
	defb 055h,000h,0aah,000h,000h,000h,000h,000h,000h,000h,000h,000h,055h,000h,0aah,000h	; 99ef  U...........U...
	defb 055h,000h,0aah,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; 99ff  U...............
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0fch	; 9a0f  ................
	defb 0fch,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,03fh	; 9a1f  ...............?
	defb 03fh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0ffh	; 9a2f  ?...............
	defb 0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00eh,01ch,038h,070h,000h	; 9a3f  .............8p.
	defb 000h,070h,038h,01ch,00eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a4f  .p8.............
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9a5f  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,070h,038h,01ch,00eh,000h	; 9a6f  ...........p8...
	defb 000h,00eh,01ch,038h,070h,000h,000h,000h,003h,007h,007h,003h,003h,001h,000h,000h	; 9a7f  ...8p...........
	defb 000h,001h,003h,003h,007h,007h,003h,000h,080h,0c0h,0e0h,0f0h,0f0h,0f8h,0fch,0fch	; 9a8f  ................
	defb 0fch,0f8h,0f0h,0f0h,0e0h,0c0h,080h,000h,003h,004h,004h,002h,002h,001h,000h,000h	; 9a9f  ................
	defb 000h,001h,002h,002h,004h,004h,003h,000h,080h,040h,020h,010h,010h,008h,004h,004h	; 9aaf  .........@ .....
	defb 004h,008h,010h,010h,020h,040h,080h,000h,000h,000h,000h,080h,0c0h,0e0h,07fh,03fh	; 9abf  .... @.........?
	defb 07fh,0e0h,0c0h,080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h	; 9acf  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,003h,007h,00fh,01fh,01fh,03fh,07fh,0ffh	; 9adf  .............?..
	defb 07fh,03fh,01fh,01fh,00fh,007h,003h,000h,080h,0c0h,0c0h,080h,080h,000h,000h,000h	; 9aef  .?..............
	defb 000h,000h,080h,080h,0c0h,0c0h,080h,000h,003h,004h,008h,010h,010h,020h,040h,080h	; 9aff  ............. @.
	defb 040h,020h,010h,010h,008h,004h,003h,000h,080h,040h,040h,080h,080h,000h,000h,000h	; 9b0f  @ .......@@.....
	defb 000h,000h,080h,080h,040h,040h,080h,000h,000h,000h,000h,000h,000h,000h,000h,081h	; 9b1f  ....@@..........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,002h,006h,00eh,0fch,0f8h	; 9b2f  ................
	defb 0fch,00eh,006h,002h,000h,000h,000h,000h,080h,040h,020h,010h,008h,000h,000h,000h	; 9b3f  .........@ .....
	defb 000h,000h,008h,010h,020h,040h,080h,000h,001h,002h,004h,008h,010h,000h,000h,000h	; 9b4f  .... @..........
	defb 000h,000h,010h,008h,004h,002h,001h,000h,000h,000h,001h,000h,000h,000h,000h,0e0h	; 9b5f  ................
	defb 000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,080h,000h,000h,000h,000h,007h	; 9b6f  ................
	defb 000h,000h,000h,000h,080h,000h,000h,000h,000h,000h,000h,000h,003h,007h,00eh,00eh	; 9b7f  ................
	defb 00eh,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,070h,070h	; 9b8f  ..............pp
	defb 070h,0e0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,001h,001h	; 9b9f  p...............
	defb 001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h,080h	; 9baf  ................
	defb 080h,000h,000h,000h,000h,000h,000h,000h,000h,000h,004h,01ch,03ch,07ch,008h,000h	; 9bbf  ............<|..
	defb 000h,008h,07ch,03ch,01ch,004h,000h,000h,000h,000h,020h,038h,03ch,03eh,010h,000h	; 9bcf  ..|<...... 8<>..
	defb 000h,010h,03eh,03ch,038h,020h,000h,000h,000h,000h,003h,002h,003h,000h,0f0h,090h	; 9bdf  ..><8 ..........
	defb 090h,0f0h,000h,003h,002h,003h,000h,000h,000h,000h,0c0h,040h,0c0h,000h,00fh,009h	; 9bef  ...........@....
	defb 009h,00fh,000h,0c0h,040h,0c0h,000h,000h,000h,000h,000h,000h,000h,003h,007h,000h	; 9bff  ....@...........
	defb 000h,007h,003h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,0c0h,0e0h,000h	; 9c0f  ................
	defb 000h,0e0h,0c0h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,00eh	; 9c1f  ................
	defb 00eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,070h	; 9c2f  ...............p
	defb 070h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,014h,025h,052h,02ch,011h	; 9c3f  p...........%R,.
	defb 008h,016h,029h,045h,022h,004h,002h,001h,000h,000h,022h,048h,044h,091h,060h,012h	; 9c4f  ..)E"....."HD.`.
	defb 0a4h,058h,090h,044h,02ah,010h,000h,000h,000h,000h,000h,000h,000h,001h,003h,00eh	; 9c5f  .X.D*...........
	defb 007h,001h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,080h	; 9c6f  ................
	defb 0e0h,040h,000h,000h,000h,000h,000h,000h,000h,000h,008h,008h,084h,042h,021h,02dh	; 9c7f  .@...........B!-
	defb 012h,009h,014h,011h,0abh,044h,009h,002h,000h,040h,080h,040h,044h,08ah,051h,020h	; 9c8f  .....D...@.@D.Q 
	defb 020h,040h,044h,04ah,031h,080h,000h,000h	; 9c9f   @DJ1...

; ----------------------------------------------------------------------
; DATOS dibujo_suelto
;   0x9ca7..0x9cc7  (32 bytes)
DATA_dibujo_suelto:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,00dh,006h,00bh,00eh,000h,000h,000h,000h	; 9ca7  ................
	defb 000h,000h,000h,000h,000h,000h,080h,0c0h,0c0h,080h,000h,000h,000h,000h,000h,000h	; 9cb7  ................

; ----------------------------------------------------------------------
; DATOS colores_del_titulo: Las cuatro franjas
;   0x9cc7..0x9ce5  (30 bytes)
DATA_colores_del_titulo:
	defb 000h,000h,000h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h	; 9cc7  ................
	defb 0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0f0h,0d0h,050h,030h,060h	; 9cd7  ...........P0`

; ----------------------------------------------------------------------
; DATOS caracteres_del_logotipo: El elefante de Sirius, seis por seis
;   0x9ce5..0x9d09  (36 bytes)
DATA_caracteres_del_logotipo:
	defb 080h,081h,082h,083h,084h,085h,086h,087h,088h,089h,08ah,08bh,08ch,08dh,08eh,08fh	; 9ce5  ................
	defb 090h,091h,092h,093h,094h,095h,096h,097h,098h,099h,09ah,09bh,09ch,09dh,09eh,09fh	; 9cf5  ................
	defb 0a0h,0a1h,0a2h,0a3h	; 9d05

; ----------------------------------------------------------------------
; DATOS letreros_del_titulo: "ASCII CORPORATION PRESENTS", "SIRIUS' TURMOIL",
;   "ALL RIGHTS RESERVED", "1982, 1983 SIRIUS" y "MSX VERSION BY URIAH
;   BARNETT"
;   0x9d09..0x9d73  (106 bytes)
DATA_letreros_del_titulo:
	defb 041h,053h,043h,049h,049h,020h,043h,04fh,052h,050h,04fh,052h,041h,054h,049h,04fh	; 9d09  ASCII CORPORATIO
	defb 04eh,020h,050h,052h,045h,053h,045h,04eh,054h,053h,053h,049h,052h,049h,055h,053h	; 9d19  N PRESENTSSIRIUS
	defb 05bh,020h,054h,055h,052h,04dh,04fh,049h,04ch,041h,04ch,04ch,020h,052h,049h,047h	; 9d29  [ TURMOILALL RIG
	defb 048h,054h,053h,020h,052h,045h,053h,045h,052h,056h,045h,044h,05ch,020h,031h,039h	; 9d39  HTS RESERVED\ 19
	defb 038h,032h,05dh,031h,039h,038h,033h,020h,053h,049h,052h,049h,055h,053h,04dh,053h	; 9d49  82]1983 SIRIUSMS
	defb 058h,020h,056h,045h,052h,053h,049h,04fh,04eh,020h,042h,059h,020h,055h,052h,049h	; 9d59  X VERSION BY URI
	defb 041h,048h,020h,042h,041h,052h,04eh,045h,054h,054h	; 9d69  AH BARNETT

; ----------------------------------------------------------------------
; DATOS dibujos_del_titulo: El logotipo y las letras
;   0x9d73..0xa0bb  (840 bytes)
DATA_dibujos_del_titulo:
	defb 000h,000h,000h,000h,000h,000h,000h,00fh,000h,000h,000h,000h,000h,000h,000h,080h	; 9d73  ................
	defb 001h,001h,001h,001h,002h,004h,078h,088h,080h,080h,080h,080h,040h,020h,01eh,011h	; 9d83  ......x.....@ ..
	defb 000h,000h,000h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,000h,000h,0f0h	; 9d93  ................
	defb 010h,020h,026h,029h,020h,020h,020h,010h,042h,02ch,030h,040h,0c0h,040h,048h,047h	; 9da3  . &)   .B,0@.@HG
	defb 024h,052h,074h,000h,000h,007h,078h,080h,024h,04ah,02eh,000h,000h,0e0h,01eh,001h	; 9db3  $Rt...x.$J......
	defb 0c2h,034h,00ch,002h,003h,002h,012h,0e2h,008h,004h,064h,094h,004h,004h,004h,008h	; 9dc3  .4........d.....
	defb 010h,010h,008h,007h,000h,000h,001h,002h,030h,04eh,041h,080h,001h,0feh,000h,000h	; 9dd3  ........0NA.....
	defb 00ch,003h,0c0h,020h,01eh,001h,080h,001h,030h,0c0h,003h,005h,078h,080h,000h,010h	; 9de3  ... ....0...x...
	defb 00ch,072h,082h,001h,080h,07eh,001h,004h,008h,008h,010h,0e0h,000h,000h,080h,040h	; 9df3  .r...~.........@
	defb 004h,005h,008h,008h,010h,010h,020h,010h,020h,00eh,008h,024h,004h,003h,000h,000h	; 9e03  ...... . ..$....
	defb 008h,000h,040h,000h,000h,000h,0e0h,050h,001h,000h,000h,000h,000h,000h,000h,000h	; 9e13  ..@....P........
	defb 009h,004h,002h,002h,001h,001h,000h,000h,020h,010h,010h,010h,008h,008h,090h,090h	; 9e23  ........ .......
	defb 008h,007h,000h,000h,000h,000h,000h,000h,002h,0feh,081h,080h,040h,020h,010h,008h	; 9e33  ............@ ..
	defb 030h,010h,010h,0e0h,000h,00dh,00ah,008h,000h,000h,000h,020h,0c0h,040h,040h,040h	; 9e43  0.......... .@@@
	defb 001h,011h,002h,00ch,010h,030h,049h,052h,010h,010h,020h,040h,040h,080h,000h,000h	; 9e53  .....0IR.. @@...
	defb 000h,000h,000h,000h,000h,000h,000h,000h,004h,002h,002h,002h,001h,002h,004h,003h	; 9e63  ................
	defb 008h,008h,008h,038h,010h,018h,0e8h,0f0h,040h,040h,045h,04ah,021h,020h,02eh,01fh	; 9e73  ...8....@@EJ! ..
	defb 09ch,080h,000h,000h,000h,087h,041h,0c1h,000h,000h,000h,000h,000h,0dfh,015h,015h	; 9e83  ......A.........
	defb 040h,020h,010h,000h,000h,000h,000h,000h,070h,088h,098h,0a8h,0c8h,088h,070h,000h	; 9e93  @ ......p.....p.
	defb 020h,060h,020h,020h,020h,020h,070h,000h,070h,088h,008h,030h,040h,080h,0f8h,000h	; 9ea3   `    p.p..0@...
	defb 0f8h,008h,010h,030h,008h,088h,070h,000h,010h,030h,050h,090h,0f8h,010h,010h,000h	; 9eb3  ...0..p..0P.....
	defb 0f8h,080h,0f0h,008h,008h,088h,070h,000h,038h,040h,080h,0f0h,088h,088h,070h,000h	; 9ec3  ......p.8@....p.
	defb 0f8h,008h,010h,020h,040h,040h,040h,000h,070h,088h,088h,070h,088h,088h,070h,000h	; 9ed3  ... @@@.p..p..p.
	defb 070h,088h,088h,078h,008h,010h,0e0h,000h,020h,050h,088h,088h,0f8h,088h,088h,000h	; 9ee3  p..x.... P......
	defb 0f0h,088h,088h,0f0h,088h,088h,0f0h,000h,070h,088h,080h,080h,080h,088h,070h,000h	; 9ef3  ........p.....p.
	defb 0f0h,088h,088h,088h,088h,088h,0f0h,000h,0f8h,080h,080h,0f0h,080h,080h,0f8h,000h	; 9f03  ................
	defb 0f8h,080h,080h,0f0h,080h,080h,080h,000h,078h,080h,080h,080h,098h,088h,078h,000h	; 9f13  ........x.....x.
	defb 088h,088h,088h,0f8h,088h,088h,088h,000h,070h,020h,020h,020h,020h,020h,070h,000h	; 9f23  ........p     p.
	defb 008h,008h,008h,008h,008h,088h,070h,000h,088h,090h,0a0h,0c0h,0a0h,090h,088h,000h	; 9f33  ......p.........
	defb 080h,080h,080h,080h,080h,080h,0f8h,000h,088h,0d8h,0a8h,0a8h,088h,088h,088h,000h	; 9f43  ................
	defb 088h,088h,0c8h,0a8h,098h,088h,088h,000h,070h,088h,088h,088h,088h,088h,070h,000h	; 9f53  ........p.....p.
	defb 0f0h,088h,088h,0f0h,080h,080h,080h,000h,070h,088h,088h,088h,0a8h,090h,068h,000h	; 9f63  ........p.....h.
	defb 0f0h,088h,088h,0f0h,0a0h,090h,088h,000h,070h,088h,080h,070h,008h,088h,070h,000h	; 9f73  ........p..p..p.
	defb 0f8h,020h,020h,020h,020h,020h,020h,000h,088h,088h,088h,088h,088h,088h,070h,000h	; 9f83  .      .......p.
	defb 088h,088h,088h,088h,088h,050h,020h,000h,088h,088h,088h,0a8h,0a8h,0d8h,088h,000h	; 9f93  .....P .........
	defb 088h,088h,050h,020h,050h,088h,088h,000h,088h,088h,050h,020h,020h,020h,020h,000h	; 9fa3  ..P P.....P    .
	defb 0f8h,008h,010h,020h,040h,080h,0f8h,000h,010h,020h,040h,000h,000h,000h,000h,000h	; 9fb3  ... @.... @.....
	defb 07eh,081h,0bdh,0a1h,0a1h,0bdh,081h,07eh,000h,000h,000h,000h,020h,020h,040h,000h	; 9fc3  ~......~....  @.
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fd3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9fe3  ................
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; 9ff3  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a003  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a013  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a023  ................
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a033  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a043  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a053  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a063  ................
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a073  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a083  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a093  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a0a3  ................
	defb 0ffh,0ffh,0ffh,000h,000h,000h,000h,000h	; a0b3  ........

; ======================================================================
; CODIGO 0xa0bb..0xa1f6  (315 bytes)
; ======================================================================



; ----------------------------------------------------------------------
; ===== EL TITULO =====
; ----------------------------------------------------------------------
prepara_el_video_del_titulo:
	ld hl,00000h		;a0bb   ; nada
	ld bc,04000h		;a0be
	xor a			;a0c1
	call 00056h		;a0c2   ; BIOS FILVRM - Fills VRAM with value
	ld bc,00000h		;a0c5   ; registro 0 del chip de video
	call 00047h		;a0c8   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,08001h		;a0cb
	call 00047h		;a0ce   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,00602h		;a0d1   ; registro 2 del chip de video
	call 00047h		;a0d4   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,08003h		;a0d7
	call 00047h		;a0da   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,00004h		;a0dd   ; registro 4 del chip de video
	call 00047h		;a0e0   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,03605h		;a0e3
	call 00047h		;a0e6   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,00706h		;a0e9   ; registro 6 del chip de video
	call 00047h		;a0ec   ; BIOS WRTVDP - Writes data in the VDP-register
	ld bc,00007h		;a0ef   ; registro 7 del chip de video
	jp 00047h		;a0f2   ; BIOS WRTVDP - Writes data in the VDP-register
seis_caracteres_del_logotipo:
	push hl			;a0f5
	push de			;a0f6
	ld bc,00006h		;a0f7
	call 0005ch		;a0fa   ; BIOS LDIRVM - Block transfers to VRAM from memory
	pop hl			;a0fd
	ld bc,00020h		;a0fe   ; un renglon de la pantalla
	add hl,bc			;a101
	pop de			;a102
	ex de,hl			;a103
	ld bc,00006h		;a104
	add hl,bc			;a107
	ret			;a108
espera_el_asterisco:		; O a que pase un rato
	ld b,014h		;a109
otra_ronda:
	ld de,01000h		;a10b
mira_una_tecla:
	push de			;a10e
	push bc			;a10f
	call 0009ch		;a110   ; BIOS CHSNS - Tests the status of the keyboard buffer
	jr z,es_el_asterisco		;a113
	call 0009fh		;a115   ; BIOS CHGET - One character input (waiting)
es_el_asterisco:
	cp 02ah		;a118
	pop bc			;a11a
	pop de			;a11b
	ret z			;a11c
	dec de			;a11d
	ld a,d			;a11e
	or e			;a11f
	jr nz,mira_una_tecla		;a120
	djnz otra_ronda		;a122   ; veinte rondas
	ret			;a124
inicio:
	ld hl,0c000h		;a125   ; el mapa, 72 por 78
	ld de,0c001h		;a128
	ld bc,003ffh		;a12b
	ld (hl),000h		;a12e
	ldir		;a130   ; 1023 bytes
	call titulo		;a132
	jp partida_nueva		;a135
titulo:
	call prepara_el_video_del_titulo		;a138
	ld hl,09d73h		;a13b   ; dibujos del titulo
	ld de,00400h		;a13e
	ld bc,00378h		;a141
	call 0005ch		;a144   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09cc7h		;a147   ; colores del titulo
	ld de,02000h		;a14a
	ld bc,0001eh		;a14d
	call 0005ch		;a150   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld ix,0c100h		;a153   ; para montar letreros
	ld b,020h		;a157
las_cuatro_franjas:
	ld (ix+000h),0d0h		;a159
	ld (ix+020h),0d8h		;a15d
	ld (ix+040h),0e0h		;a161
	ld (ix+060h),0e8h		;a165
	inc ix		;a169
	djnz las_cuatro_franjas		;a16b
	ld hl,0c100h		;a16d   ; para montar letreros
	ld de,018a0h		;a170
	ld bc,00080h		;a173
	call 0005ch		;a176   ; BIOS LDIRVM - Block transfers to VRAM from memory
	ld hl,09ce5h		;a179   ; caracteres del logotipo
	ld de,0186eh		;a17c
	ld b,006h		;a17f
otra_fila_del_logotipo:
	push bc			;a181
	call seis_caracteres_del_logotipo		;a182
	pop bc			;a185
	djnz otra_fila_del_logotipo		;a186
	ld hl,09d09h		;a188   ; letreros del titulo
	ld de,01943h		;a18b
	ld bc,0001ah		;a18e
	call pinta_un_letrero		;a191   ; De ASCII a los caracteres del titulo
	ld hl,09d23h		;a194
	ld de,01988h		;a197
	ld bc,0000fh		;a19a
	call pinta_un_letrero		;a19d   ; De ASCII a los caracteres del titulo
	ld hl,09d32h		;a1a0
	ld de,01ae7h		;a1a3
	ld bc,00013h		;a1a6
	call pinta_un_letrero		;a1a9   ; De ASCII a los caracteres del titulo
	ld hl,09d45h		;a1ac
	ld de,019c7h		;a1af
	ld bc,00012h		;a1b2
	call pinta_un_letrero		;a1b5   ; De ASCII a los caracteres del titulo
	ld hl,09d57h		;a1b8
	ld de,01a42h		;a1bb
	ld bc,0001ch		;a1be
	call pinta_un_letrero		;a1c1   ; De ASCII a los caracteres del titulo
	ld bc,0c001h		;a1c4
	call 00047h		;a1c7   ; BIOS WRTVDP - Writes data in the VDP-register
	call espera_el_asterisco		;a1ca   ; O a que pase un rato
	ld bc,08001h		;a1cd
	call 00047h		;a1d0   ; BIOS WRTVDP - Writes data in the VDP-register
	ret			;a1d3
pinta_un_letrero:		; De ASCII a los caracteres del titulo
	push bc			;a1d4
	push de			;a1d5
	ld b,c			;a1d6
	ld de,0c000h		;a1d7   ; el mapa, 72 por 78
otra_letra:
	ld a,(hl)			;a1da   ; un hueco se queda igual
	cp 020h		;a1db
	jr z,siguiente_letra		;a1dd
	cp 03ah		;a1df
	jr c,una_cifra		;a1e1
	add a,06eh		;a1e3   ; las letras
	jr siguiente_letra		;a1e5
una_cifra:
	add a,075h		;a1e7
siguiente_letra:
	ld (de),a			;a1e9
	inc hl			;a1ea
	inc de			;a1eb
	djnz otra_letra		;a1ec
	pop de			;a1ee
	pop bc			;a1ef
	ld hl,0c000h		;a1f0   ; el mapa, 72 por 78
	jp 0005ch		;a1f3   ; BIOS LDIRVM - Block transfers to VRAM from memory

; ----------------------------------------------------------------------
; DATOS otra_pantalla_sin_usar: Una version vieja de la pantalla del titulo.
;   No la llama nadie
;   0xa1f6..0xa22c  (54 bytes)
DATA_otra_pantalla_sin_usar:
	defb 0cdh,0bbh,0a0h,021h,000h,0c1h,011h,001h,0c1h,001h,01fh,000h,036h,0f0h,0edh,0b0h	; a1f6  ...!........6...
	defb 021h,000h,0c1h,011h,000h,020h,001h,000h,001h,0cdh,05ch,000h,001h,001h,0c0h,0cdh	; a206  !.... ....\.....
	defb 047h,000h,0cdh,009h,0a1h,001h,001h,080h,0cdh,047h,000h,0c9h,000h,000h,000h,000h	; a216  G........G......
	defb 000h,000h,000h,000h,000h,000h	; a226

; ----------------------------------------------------------------------
; DATOS relleno_1: Ceros
;   0xa22c..0xaf0c  (3296 bytes)
DATA_relleno_1:
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a22c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a23c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a24c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a25c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a26c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a27c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a28c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a29c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a2fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a30c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a31c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a32c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a33c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a34c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a35c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a36c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a37c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a38c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a39c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a3fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a40c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a41c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a42c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a43c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a44c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a45c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a46c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a47c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a48c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a49c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a4fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a50c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a51c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a52c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a53c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a54c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a55c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a56c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a57c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a58c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a59c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a5fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a60c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a61c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a62c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a63c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a64c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a65c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a66c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a67c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a68c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a69c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a6fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a70c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a71c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a72c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a73c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a74c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a75c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a76c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a77c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a78c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a79c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a7fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a80c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a81c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a82c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a83c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a84c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a85c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a86c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a87c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a88c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a89c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a8fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a90c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a91c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a92c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a93c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a94c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a95c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a96c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a97c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a98c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a99c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; a9fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa0c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa1c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa2c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa3c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa4c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa5c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa6c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa7c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa8c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aa9c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aaac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aabc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aacc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aadc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aaec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aafc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab0c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab1c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab2c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab3c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab4c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab5c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab6c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab7c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab8c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ab9c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abbc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abcc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abdc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; abfc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac0c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac1c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac2c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac3c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac4c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac5c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac6c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac7c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac8c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ac9c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acbc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; accc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acdc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; acfc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad0c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad1c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad2c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad3c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad4c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad5c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad6c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad7c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad8c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ad9c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adbc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adcc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; addc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; adfc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae0c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae1c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae2c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae3c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae4c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae5c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae6c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae7c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae8c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ae9c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aeac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aebc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aecc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aedc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aeec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; aefc  ................

; ----------------------------------------------------------------------
; DATOS resto_del_Apple_1: Casi todo ceros
;   0xaf0c..0xb400  (1268 bytes)
DATA_resto_del_Apple_1:
	defb 012h,00eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af0c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af1c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af2c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af3c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af4c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af5c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af6c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af7c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af8c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; af9c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afbc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afcc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afdc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; afec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; affc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b00c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b01c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b02c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b03c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b04c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b05c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b06c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b07c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b08c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b09c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b0fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b10c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b11c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b12c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b13c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b14c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b15c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b16c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b17c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b18c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b19c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b1fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b20c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b21c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b22c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b23c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b24c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b25c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b26c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b27c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b28c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b29c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2ec  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b2fc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b30c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b31c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b32c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b33c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b34c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b35c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b36c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b37c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b38c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b39c  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3ac  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3bc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3cc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3dc  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b3ec  ................
	defb 000h,000h,000h,000h	; b3fc

; ----------------------------------------------------------------------
; DATOS resto_del_Apple_II_buffers: Lo que habia en la memoria del Apple II:
;   el fichero "HELLO", tres veces
;   0xb400..0xb660  (608 bytes)
DATA_resto_del_Apple_II_buffers:
	defb 012h,00fh,012h,00fh,000h,000h,000h,001h,000h,07ah,000h,000h,000h,07ah,000h,0ffh	; b400  .........z...z..
	defb 0ffh,000h,001h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,002h,000h,000h	; b410  ................
	defb 000h,000h,000h,000h,000h,001h,060h,001h,001h,011h,000h,000h,000h,0c8h,0c5h,0cch	; b420  ......`.........
	defb 0cch,0cfh,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; b430  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,000h,098h,000h,097h,000h	; b440  ................
	defb 096h,000h,000h,000h,000h,000h,000h,012h,00fh,012h,00fh,000h,000h,000h,001h,000h	; b450  ................
	defb 07ah,000h,000h,000h,07ah,000h,0ffh,0ffh,000h,001h,000h,000h,000h,000h,001h,000h	; b460  z...z...........
	defb 000h,000h,000h,000h,002h,000h,000h,000h,000h,000h,000h,000h,001h,060h,001h,001h	; b470  .............`..
	defb 011h,000h,000h,000h,0c8h,0c5h,0cch,0cch,0cfh,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; b480  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; b490  ................
	defb 0a0h,0a0h,000h,098h,000h,097h,000h,096h,000h,000h,000h,000h,000h,000h,012h,00fh	; b4a0  ................
	defb 012h,00fh,000h,000h,000h,001h,000h,07ah,000h,000h,000h,07ah,000h,0ffh,0ffh,000h	; b4b0  .......z...z....
	defb 001h,000h,000h,000h,000h,001h,000h,000h,000h,000h,000h,002h,000h,000h,000h,000h	; b4c0  ................
	defb 000h,000h,000h,001h,060h,001h,001h,011h,000h,000h,000h,0c8h,0c5h,0cch,0cch,0cfh	; b4d0  ....`...........
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h	; b4e0  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,000h,098h,000h,097h,000h,000h,000h	; b4f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b500  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b510  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b520  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b530  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b540  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,01ah	; b550  ................
	defb 00eh,01ah,00dh,01ah,00ch,01ah,00bh,01ah,00ah,01ah,009h,01ah,008h,01ah,007h,01ah	; b560  ................
	defb 006h,01ah,005h,01ah,004h,01ah,003h,01ah,002h,01ah,001h,01ah,000h,01bh,00ch,01bh	; b570  ................
	defb 00bh,01bh,00ah,01bh,009h,01bh,008h,01bh,007h,01bh,006h,01bh,005h,01bh,004h,01bh	; b580  ................
	defb 003h,01bh,002h,01bh,001h,01bh,000h,01ch,00fh,01ch,00eh,01ch,00dh,01ch,00ch,01ch	; b590  ................
	defb 00bh,01ch,00ah,01ch,009h,01ch,008h,01ch,007h,01ch,006h,01ch,005h,01ch,004h,01ch	; b5a0  ................
	defb 003h,01ch,002h,01ch,001h,01ch,000h,01dh,00bh,01dh,00ah,01dh,009h,01dh,008h,01dh	; b5b0  ................
	defb 007h,01dh,006h,01dh,005h,01dh,004h,01dh,003h,01dh,002h,01dh,001h,01dh,000h,01fh	; b5c0  ................
	defb 00fh,01fh,00eh,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b5f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b600  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b610  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b620  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b630  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b640  ................
	defb 000h,000h,000h,01ah,00fh,01ah,00fh,0c2h,01ah,00eh,001h,069h,07ah,000h,000h,000h	; b650  ...........iz...

; ----------------------------------------------------------------------
; DATOS resto_del_Apple_II_nombre: "MSX TURMOIL", el fichero con el que se
;   hizo este cartucho
;   0xb660..0xbcf1  (1681 bytes)
DATA_resto_del_Apple_II_nombre:
	defb 07ah,000h,000h,000h,000h,001h,000h,000h,004h,000h,000h,040h,000h,000h,004h,000h	; b660  z..........@....
	defb 002h,000h,00eh,01ah,0ffh,0fch,000h,000h,004h,060h,001h,0ffh,011h,000h,000h,000h	; b670  .........`......
	defb 0cdh,0d3h,0d8h,0a0h,0d4h,0d5h,0d2h,0cdh,0cfh,0c9h,0cch,0a0h,0a0h,0a0h,0a0h,0a0h	; b680  ................
	defb 0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,0a0h,053h,09ah	; b690  ..............S.
	defb 053h,099h,053h,098h,02dh,098h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6a0  S.S.-...........
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b6f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b700  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b710  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b720  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b730  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b740  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b750  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b760  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b770  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b780  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b790  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b7f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b800  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b810  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b820  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b830  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b840  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b850  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b860  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b870  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b880  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b890  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b8f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b900  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b910  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b920  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b930  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b940  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b950  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b960  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b970  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b980  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b990  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9a0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9b0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9c0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9d0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9e0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; b9f0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba70  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba80  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; ba90  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; baa0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bab0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bac0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bad0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bae0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; baf0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb70  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb80  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bb90  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bba0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbb0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbc0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbe0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bbf0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc00  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc10  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc20  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc30  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc40  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc50  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc60  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc70  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc80  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bc90  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bca0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcb0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcc0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bcd0  ................
	defb 000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h,000h	; bce0  ................
	defb 000h	; bcf0

; ----------------------------------------------------------------------
; DATOS resto_del_Apple_II_DOS: Un trozo del sistema DOS 3.3, en codigo del
;   6502
;   0xbcf1..0xc000  (783 bytes)
DATA_resto_del_Apple_II_DOS:
	defb 0a6h,09ch,0a6h,09bh,0a6h,09ah,080h,09ah,000h,000h,000h,000h,000h,000h,000h,0d3h	; bcf1  ................
	defb 09ch,081h,09eh,0bdh,09eh,075h,0aah,093h,0aah,060h,0aah,000h,09dh,0bbh,0b5h,0eah	; bd01  .....u...`......
	defb 09eh,011h,09fh,022h,09fh,02eh,09fh,051h,09fh,060h,09fh,070h,09fh,04eh,0a5h,012h	; bd11  ..."...Q.`.p.N..
	defb 0a4h,096h,0a3h,0d0h,0a4h,0efh,0a4h,062h,0a2h,070h,0a2h,074h,0a2h,0e9h,0a2h,01ah	; bd21  .......b.p.t....
	defb 0a5h,0c5h,0a5h,00fh,0a5h,0dch,0a5h,0a2h,0a2h,097h,0a2h,080h,0a2h,06dh,0a5h,032h	; bd31  .............m.2
	defb 0a2h,03ch,0a2h,028h,0a2h,02dh,0a2h,050h,0a2h,079h,0a5h,09dh,0a5h,030h,0a3h,05ch	; bd41  .<.(.-.P.y...0.\
	defb 0a3h,08dh,0a3h,07ch,0a2h,0fch,0a4h,0fch,0a4h,065h,0d8h,000h,0e0h,03ch,0d4h,0f2h	; bd51  ...|.....e...<..
	defb 0d4h,036h,0e8h,0e5h,0a4h,0e3h,0e3h,000h,0e0h,003h,0e0h,0fch,0a4h,0fch,0a4h,065h	; bd61  .6.............e
	defb 0d8h,000h,0e0h,03ch,0d4h,0f2h,0d4h,006h,0a5h,006h,0a5h,067h,010h,084h,09dh,03ch	; bd71  ...<.......g...<
	defb 00ch,0f2h,00ch,0adh,0e9h,0b7h,04ah,04ah,04ah,04ah,08dh,06ah,0aah,0adh,0eah,0b7h	; bd81  ......JJJJ.j....
	defb 08dh,068h,0aah,0adh,000h,0e0h,049h,020h,0d0h,011h,08dh,0b6h,0aah,0a2h,00ah,0bdh	; bd91  .h....I ........
	defb 061h,09dh,09dh,055h,09dh,0cah,0d0h,0f7h,04ch,0bch,09dh,0a9h,040h,08dh,0b6h,0aah	; bda1  a..U....L...@...
	defb 0a2h,00ch,0bdh,06bh,09dh,09dh,055h,09dh,0cah,0d0h,0f7h,038h,0b0h,012h,0adh,0b6h	; bdb1  ...k..U....8....
	defb 0aah,0d0h,004h,0a9h,020h,0d0h,005h,00ah,010h,005h,0a9h,04ch,020h,0b2h,0a5h,018h	; bdc1  .... ......L ...
	defb 008h,020h,051h,0a8h,0a9h,000h,08dh,05eh,0aah,08dh,052h,0aah,028h,06ah,08dh,051h	; bdd1  . Q....^..R.(j.Q
	defb 0aah,030h,003h,06ch,05eh,09dh,06ch,05ch,09dh,00ah,010h,019h,08dh,0b6h,0aah,0a2h	; bde1  .0.l^.l\........
	defb 00ch,0bdh,077h,09dh,09dh,055h,09dh,0cah,0d0h,0f7h,0a2h,01dh,0bdh,093h,0aah,09dh	; bdf1  ..w..U..........
	defb 075h,0aah,0cah,010h,0f7h,0adh,0b1h,0aah,08dh,057h,0aah,020h,0d4h,0a7h,0adh,0b3h	; be01  u........W. ....
	defb 0aah,0f0h,009h,048h,020h,09dh,0a6h,068h,0a0h,000h,091h,040h,020h,05bh,0a7h,0adh	; be11  ...H ..h...@ [..
	defb 05fh,0aah,0d0h,020h,0a2h,02fh,0bdh,051h,09eh,09dh,0d0h,003h,0cah,010h,0f7h,0adh	; be21  _.. ./.Q........
	defb 053h,09eh,08dh,0f3h,003h,049h,0a5h,08dh,0f4h,003h,0adh,052h,09eh,08dh,0f2h,003h	; be31  S....I.....R....
	defb 0a9h,006h,0d0h,005h,0adh,062h,0aah,0f0h,006h,08dh,05fh,0aah,04ch,080h,0a1h,060h	; be41  .....b...._.L..`
	defb 04ch,0bfh,09dh,04ch,084h,09dh,04ch,0fdh,0aah,04ch,0b5h,0b7h,0adh,00fh,09dh,0ach	; be51  L..L..L..L......
	defb 00eh,09dh,060h,0adh,0c2h,0aah,0ach,0c1h,0aah,060h,04ch,051h,0a8h,0eah,0eah,04ch	; be61  ..`......`LQ...L
	defb 059h,0fah,04ch,065h,0ffh,04ch,058h,0ffh,04ch,065h,0ffh,04ch,065h,0ffh,065h,0ffh	; be71  Y.Le.LX.Le.Le.e.
	defb 020h,0d1h,09eh,0adh,051h,0aah,0f0h,015h,048h,0adh,05ch,0aah,091h,028h,068h,030h	; be81   ...Q...H.\..(h0
	defb 003h,04ch,026h,0a6h,020h,0eah,09dh,0a4h,024h,0a9h,060h,091h,028h,0adh,0b3h,0aah	; be91  .L&. ...$.`.(...
	defb 0f0h,003h,020h,082h,0a6h,0a9h,003h,08dh,052h,0aah,020h,0bah,09fh,020h,0bah,09eh	; bea1  .. .....R. .. ..
	defb 08dh,05ch,0aah,08eh,05ah,0aah,04ch,0b3h,09fh,06ch,038h,000h,020h,0d1h,09eh,0adh	; beb1  .\..Z.L..l8. ...
	defb 052h,0aah,00ah,0aah,0bdh,011h,09dh,048h,0bdh,010h,09dh,048h,0adh,05ch,0aah,060h	; bec1  R......H...H.\.`
	defb 08dh,05ch,0aah,08eh,05ah,0aah,08ch,05bh,0aah,0bah,0e8h,0e8h,08eh,059h,0aah,0a2h	; bed1  .\..Z..[.....Y..
	defb 003h,0bdh,053h,0aah,095h,036h,0cah,010h,0f8h,060h,0aeh,0b7h,0aah,0f0h,003h,04ch	; bee1  ..S..6...`.....L
	defb 078h,09fh,0aeh,051h,0aah,0f0h,008h,0c9h,0bfh,0f0h,075h,0c5h,033h,0f0h,027h,0a2h	; bef1  x..Q......u.3.'.
	defb 002h,08eh,052h,0aah,0cdh,0b2h,0aah,0d0h,019h,0cah,08eh,052h,0aah,0cah,08eh,05dh	; bf01  ..R........R...]
	defb 0aah,0aeh,05dh,0aah,09dh,000h,002h,0e8h,08eh,05dh,0aah,0c9h,08dh,0d0h,075h,04ch	; bf11  ..]......]....uL
	defb 0cdh,09fh,0c9h,08dh,0d0h,07dh,0a2h,000h,08eh,052h,0aah,04ch,0a4h,09fh,0a2h,000h	; bf21  .....}...R.L....
	defb 08eh,052h,0aah,0c9h,08dh,0f0h,007h,0adh,0b3h,0aah,0f0h,067h,0d0h,05eh,048h,038h	; bf31  .R.........g.^H8
	defb 0adh,0b3h,0aah,0d0h,003h,020h,05eh,0a6h,068h,090h,0ech,0aeh,05ah,0aah,04ch,015h	; bf41  ..... ^.h...Z.L.
	defb 09fh,0c9h,08dh,0d0h,005h,0a9h,005h,08dh,052h,0aah,020h,00eh,0a6h,04ch,099h,09fh	; bf51  ........R. ..L..
	defb 0cdh,0b2h,0aah,0f0h,085h,0c9h,08ah,0f0h,0f1h,0a2h,004h,08eh,052h,0aah,0d0h,0e1h	; bf61  ............R...
	defb 0a9h,000h,08dh,052h,0aah,0f0h,025h,0a9h,000h,08dh,0b7h,0aah,020h,051h,0a8h,04ch	; bf71  ...R..%..... Q.L
	defb 0dch,0a4h,0adh,000h,002h,0cdh,0b2h,0aah,0f0h,00ah,0a9h,08dh,08dh,000h,002h,0a2h	; bf81  ................
	defb 000h,08eh,05ah,0aah,0a9h,040h,0d0h,006h,0a9h,010h,0d0h,002h,0a9h,020h,02dh,05eh	; bf91  ..Z..@....... -^
	defb 0aah,0f0h,00fh,020h,0bah,09fh,020h,0c5h,09fh,08dh,05ch,0aah,08ch,05bh,0aah,08eh	; bfa1  ... .. ...\..[..
	defb 05ah,0aah,020h,051h,0a8h,0aeh,059h,0aah,09ah,0adh,05ch,0aah,0ach,05bh,0aah,0aeh	; bfb1  Z. Q..Y...\..[..
	defb 05ah,0aah,038h,060h,06ch,036h,000h,0a9h,08dh,04ch,0c5h,09fh,0a0h,0ffh,08ch,05fh	; bfc1  Z.8`l6...L....._
	defb 0aah,0c8h,08ch,062h,0aah,0eeh,05fh,0aah,0a2h,000h,008h,0bdh,000h,002h,0cdh,0b2h	; bfd1  ...b.._.........
	defb 0aah,0d0h,001h,0e8h,08eh,05dh,0aah,020h,0a4h,0a1h,029h,07fh,059h,084h,0a8h,0c8h	; bfe1  .....]. ..).Y...
	defb 00ah,0f0h,002h,068h,008h,090h,0f0h,028h,0f0h,020h,0b9h,084h,0a8h,0d0h,0d6h	; bff1  ...h...(. .....
