; ==========================================================================
; ULISES - MSX (Opera Soft) - el cargador
; ==========================================================================
; Generado por tools/mkasm.py a partir del trazado de flujo real.
; Los comentarios provienen de tools/../src/*.notes y estan anclados a
; direccion, de modo que sobreviven a un retrazado.
; ==========================================================================

	org 0x0c000


; ======================================================================
; CODIGO 0xc000..0xc0ae  (174 bytes)
; ======================================================================


arranque:		; Busca 64 KB de RAM y prepara la ranura de la BIOS
	ld hl,arranque		;c000   ; la rutina: busca 64 KB de RAM y prepara la ranura de la BIOS
	ld sp,0f000h		;c003   ; la pagina 1, en 0x4000
	ld h,040h		;c006
	call busca_ram		;c008   ; A, la ranura con RAM en la pagina de H
	jp c,00000h		;c00b   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT] | sin RAM en la pagina 1, reinicia el ordenador
	ld h,040h		;c00e   ; la pagina 1
	call cambia_pagina		;c010   ; pone la ranura A en la pagina de HL
	ld h,000h		;c013   ; la pagina 0
	call busca_ram		;c015   ; A, la ranura con RAM en la pagina de H
	jp c,00000h		;c018   ; BIOS CHKRAM - Tests RAM and sets RAM slot for the system  [alias: STARTUP, RESET, BOOT] | sin RAM en la pagina 0, reinicia
	ld (0c1a1h),a		;c01b   ; la ranura con RAM en la pagina 0
	call pone_ram		;c01e   ; RAM en la pagina 0
	ld a,0c3h		;c021   ; el codigo de jp
	ld hl,calslt		;c023   ; la rutina: llama a la rutina IX de la BIOS con la RAM puesta en la pagina 0
	ld (0001ch),a		;c026   ; en 0x001C, donde la BIOS tiene CALSLT
	ld (0001dh),hl		;c029   ; y su direccion
	ld a,0c9h		;c02c   ; el codigo de ret
	ld (00038h),a		;c02e   ; la interrupcion, en 0x0038, no hace nada
	jp carga		;c031   ; lee los tres trozos de la cinta y entra en el juego
busca_ram:		; A, la ranura con RAM en la pagina de H; acarreo si no hay
	ld b,010h		;c034   ; 16 vueltas
busca_ram_1:
	push bc			;c036   ; guarda BC mientras llama a la BIOS
	ld a,b			;c037   ; de 15 a 0
	dec a			;c038   ; cuatro ranuras, con cuatro secundarias
	cp 004h		;c039   ; las cuatro primeras, sin secundaria
	jr c,busca_ram_2		;c03b   ; si: adelante, a 0xC03F: la ranura que se esta probando
	set 7,a		;c03d   ; ranura expandida
busca_ram_2:
	ld (0c1a2h),a		;c03f   ; la ranura que se esta probando
	ld e,0aah		;c042   ; el byte de prueba
	call 00014h		;c044   ; BIOS WRSLT - Writes a value to an address in another slot | WRSLT: escribe un byte en otra ranura
	ld a,(0c1a2h)		;c047   ; la ranura que se esta probando
	call 0000ch		;c04a   ; BIOS RDSLT - Reads the value of an address in another slot | RDSLT: lee un byte de otra ranura
	cp 0aah		;c04d   ; se ha escrito?
	pop bc			;c04f   ; BC otra vez, como en 0xC036
	jr z,busca_ram_3		;c050   ; si: adelante, a 0xC056: la ranura que se esta probando
	djnz busca_ram_1		;c052   ; repite desde 0xC036, 16 vueltas: de 15 a 0
	scf			;c054   ; acarreo: busca_ram dice que no
	ret			;c055   ; sale con acarreo de busca_ram
busca_ram_3:
	ld a,(0c1a2h)		;c056   ; la ranura que se esta probando
	or a			;c059   ; sin acarreo: hay RAM
	ret			;c05a   ; fin de busca_ram
calslt:		; Llama a la rutina IX de la BIOS con la RAM puesta en la pagina 0
	call pone_bios		;c05b   ; la BIOS en la pagina 0
	call salta_ix		;c05e   ; jp
	call pone_ram		;c061   ; RAM en la pagina 0
	ei			;c064   ; vuelven las interrupciones, y con ellas la musica
	ret			;c065   ; fin de calslt
salta_ix:		; jp (ix)
	jp (ix)		;c066   ; la rutina de la BIOS que se ha pedido
pone_ram:		; RAM en la pagina 0
	di			;c068   ; sin interrupciones mientras: la pagina 0
	push hl			;c069   ; guarda HL mientras llama a cambia_pagina
	push de			;c06a   ; guarda DE mientras llama a cambia_pagina
	push bc			;c06b   ; guarda BC mientras llama a cambia_pagina
	push af			;c06c   ; guarda A y banderas mientras llama a cambia_pagina
	ld hl,00000h		;c06d   ; la pagina 0
	ld a,(0c1a1h)		;c070   ; la ranura con RAM en la pagina 0
	call cambia_pagina		;c073   ; pone la ranura A en la pagina de HL
	pop af			;c076   ; A y banderas otra vez, como en 0xC06C
	pop bc			;c077   ; BC otra vez, como en 0xC06B
	pop de			;c078   ; DE otra vez, como en 0xC06A
	pop hl			;c079   ; HL otra vez, como en 0xC069
	ret			;c07a   ; fin de pone_ram
pone_bios:		; La BIOS en la pagina 0
	di			;c07b   ; sin interrupciones mientras: la pagina 0
	push hl			;c07c   ; guarda HL mientras llama a cambia_pagina
	push bc			;c07d   ; guarda BC mientras llama a cambia_pagina
	push de			;c07e   ; guarda DE mientras llama a cambia_pagina
	push af			;c07f   ; guarda A y banderas mientras llama a cambia_pagina
	ld hl,00000h		;c080   ; la pagina 0
	ld a,(0fcc1h)		;c083   ; la ranura de la BIOS
	call cambia_pagina		;c086   ; pone la ranura A en la pagina de HL
	pop af			;c089   ; A y banderas otra vez, como en 0xC07F
	pop de			;c08a   ; DE otra vez, como en 0xC07E
	pop bc			;c08b   ; BC otra vez, como en 0xC07D
	pop hl			;c08c   ; HL otra vez, como en 0xC07C
	ret			;c08d   ; fin de pone_bios
cambia_pagina:		; Pone la ranura A en la pagina de HL
	call mascaras		;c08e   ; B, C, D y E
	jp m,cambia_pagina_1		;c091   ; expandida: hay que cambiar tambien la secundaria
	in a,(0a8h)		;c094   ; las ranuras de las cuatro paginas
	and c			;c096   ; quita la pagina que cambia
	or b			;c097   ; y pone la ranura nueva
	out (0a8h),a		;c098   ; las ranuras de las cuatro paginas
	ret			;c09a   ; fin de cambia_pagina
cambia_pagina_1:
	push hl			;c09b   ; guarda HL mientras llama a subranura
	call subranura		;c09c   ; cambia la ranura secundaria, en 0xFFFF
	ld c,a			;c09f   ; C, la ranura primaria
	ld b,000h		;c0a0   ; BC, para sumarlo
	ld a,l			;c0a2   ; lo que habia en las demas paginas
	and h			;c0a3   ; sin tocarlas
	or d			;c0a4   ; mas la secundaria nueva
	ld hl,0fcc5h		;c0a5   ; SLTTBL: la copia de las ranuras secundarias
	add hl,bc			;c0a8   ; la de esta ranura
	ld (hl),a			;c0a9   ; lo guarda en SLTTBL: la copia de las ranuras secundarias
	pop hl			;c0aa   ; HL otra vez: A, la primaria, ya sin el bit 7
	ld a,c			;c0ab   ; A, la primaria, ya sin el bit 7
	jr cambia_pagina		;c0ac   ; pone la ranura A en la pagina de HL

; ----------------------------------------------------------------------
; DATOS restos_1: Codigo que nadie llama: el principio de una llamada entre
;   ranuras como la de la BIOS; acaba en jp 0xC38F, fuera de este trozo
;   0xc0ae..0xc0c5  (23 bytes)
DATA_restos_1:
	defb 0d9h,008h,0fdh,0e5h,0f1h,0ddh,0e5h,0e1h,0cdh,0c5h,0c0h,0fah,0eah,0c0h,0dbh,0a8h	; c0ae  ................
	defb 0f5h,0a1h,0b0h,0d9h,0c3h,08ch,0f3h	; c0be

; ======================================================================
; CODIGO 0xc0c5..0xc0ea  (37 bytes)
; ======================================================================


mascaras:		; B, C, D y E: los bits de la ranura y de la pagina; S si es expandida
	di			;c0c5   ; sin interrupciones mientras: la direccion
	push af			;c0c6   ; guarda A y banderas: hace falta para otra cosa (la direccion)
	ld a,h			;c0c7   ; la direccion
	rlca			;c0c8   ; los bits altos, abajo: la direccion
	rlca			;c0c9   ; los bits altos, abajo: la direccion
	and 003h		;c0ca   ; la pagina, de 0 a 3
	ld e,a			;c0cc   ; E, la pagina
	ld a,0c0h		;c0cd   ; los dos bits de la pagina 3
mascaras_1:
	rlca			;c0cf   ; los dos bits de la pagina siguiente
	rlca			;c0d0   ; ya en su sitio
	dec e			;c0d1   ; una pagina menos
	jp p,mascaras_1		;c0d2   ; hasta la pagina pedida
	ld e,a			;c0d5   ; E, los dos bits de esa pagina
	cpl			;c0d6   ; los de las demas
	ld c,a			;c0d7   ; C, la mascara para conservarlas
	pop af			;c0d8   ; A y banderas otra vez: la ranura primaria
	push af			;c0d9   ; guarda A y banderas: el bucle lo gasta
	and 003h		;c0da   ; la ranura primaria
	inc a			;c0dc   ; de 1 a 4
	ld b,a			;c0dd   ; B, las vueltas
	ld a,0abh		;c0de   ; 0xAB + 0x55 = 0: la ranura 0 en las cuatro paginas
mascaras_2:
	add a,055h		;c0e0   ; la ranura siguiente en las cuatro paginas
	djnz mascaras_2		;c0e2   ; repite desde 0xC0E0, B vueltas: la ranura siguiente en las cuatro
	ld d,a			;c0e4   ; D, la ranura repetida
	and e			;c0e5   ; solo en la pagina que cambia
	ld b,a			;c0e6   ; B, los bits que hay que poner
	pop af			;c0e7   ; A y banderas otra vez, como en 0xC0D9
	and a			;c0e8   ; sale sin acarreo, y con Z si A es cero
	ret			;c0e9   ; sale con Z si A es cero, y sin acarreo de mascaras

; ----------------------------------------------------------------------
; DATOS restos_2: Codigo que nadie llama: la misma llamada, cuando la ranura
;   es expandida
;   0xc0ea..0xc12e  (68 bytes)
DATA_restos_2:
	defb 0f5h,0e6h,003h,020h,006h,07ch,0e6h,0c0h,0cah,062h,0c1h,0f1h,0cdh,02eh,0c1h,0f5h	; c0ea  ... .|...b......
	defb 0fdh,0e1h,0e5h,0c5h,04fh,006h,000h,07dh,0a4h,0b2h,021h,0c5h,0fch,009h,077h,0e5h	; c0fa  ....O..}..!...w.
	defb 008h,0d9h,0cdh,0aeh,0c0h,0d9h,008h,0e1h,0c1h,0d1h,0edh,057h,0f5h,078h,0e6h,03fh	; c10a  ...........W.x.?
	defb 0b1h,0f3h,0d3h,0a8h,07bh,032h,0ffh,0ffh,078h,0d3h,0a8h,073h,0f1h,0e2h,02bh,0c1h	; c11a  ....{2..x..s..+.
	defb 0fbh,008h,0d9h,0c9h	; c12a

; ======================================================================
; CODIGO 0xc12e..0xc162  (52 bytes)
; ======================================================================


subranura:		; Cambia la ranura secundaria, en 0xFFFF
	push af			;c12e   ; guarda A y banderas: hace falta para otra cosa (la ranura repetida)
	ld a,d			;c12f   ; la ranura repetida
	and 0c0h		;c130   ; solo la pagina 3
	ld c,a			;c132   ; C, esos dos bits
	pop af			;c133   ; A y banderas otra vez: D, la ranura pedida, con su secundaria
	push af			;c134   ; guarda A y banderas: hace falta para otra cosa (D, la ranura pedida, con su secundaria)
	ld d,a			;c135   ; D, la ranura pedida, con su secundaria
	in a,(0a8h)		;c136   ; las ranuras de las cuatro paginas
	ld b,a			;c138   ; B, lo que habia
	and 03fh		;c139   ; quita la pagina 3
	or c			;c13b   ; la ranura que se cambia, en la pagina 3: alli se ve 0xFFFF
	out (0a8h),a		;c13c   ; las ranuras de las cuatro paginas
	ld a,d			;c13e   ; la ranura pedida
	rrca			;c13f   ; los bits bajos, arriba: la ranura pedida
	rrca			;c140   ; los bits bajos, arriba: la ranura pedida
	and 003h		;c141   ; la secundaria: bits 2 y 3
	ld d,a			;c143   ; D, las vueltas
	ld a,0abh		;c144   ; 0xAB + 0x55 = 0: la secundaria 0 en las cuatro paginas
subranura_1:
	add a,055h		;c146   ; la secundaria siguiente en las cuatro paginas
	dec d			;c148   ; una vuelta menos
	jp p,subranura_1		;c149   ; hasta la secundaria pedida
	and e			;c14c   ; solo en la pagina que cambia
	ld d,a			;c14d   ; D, los bits que hay que poner
	ld a,e			;c14e   ; la mascara de la pagina
	cpl			;c14f   ; al reves: las demas
	ld h,a			;c150   ; H, la mascara para conservarlas
	ld a,(0ffffh)		;c151   ; el registro de la secundaria
	cpl			;c154   ; se lee al reves
	ld l,a			;c155   ; L, lo que habia
	and h			;c156   ; sin la pagina que cambia
	or d			;c157   ; con la secundaria nueva
	ld (0ffffh),a		;c158   ; la pone
	ld a,b			;c15b   ; las ranuras de antes
	out (0a8h),a		;c15c   ; las ranuras de las cuatro paginas
	pop af			;c15e   ; A y banderas otra vez: solo la primaria
	and 003h		;c15f   ; solo la primaria
	ret			;c161   ; fin de subranura

; ----------------------------------------------------------------------
; DATOS restos_3: Codigo que nadie llama: el final de esa llamada, que repone
;   las ranuras
;   0xc162..0xc1a1  (63 bytes)
DATA_restos_3:
	defb 0f1h,016h,0fch,0e6h,00ch,00fh,00fh,067h,0dbh,0a8h,047h,0e6h,03fh,0d3h,0a8h,03ah	; c162  .......g..G.?..:
	defb 0ffh,0ffh,02fh,04fh,0a2h,0b4h,05fh,032h,0ffh,0ffh,078h,0a2h,0d3h,0a8h,078h,032h	; c172  ../O.._2..x...x2
	defb 0c5h,0ffh,0c5h,0d9h,008h,0cdh,098h,0f3h,0f3h,008h,0d9h,0c1h,078h,0e6h,03fh,0d3h	; c182  ............x.?.
	defb 0a8h,079h,032h,0ffh,0ffh,078h,0d3h,0a8h,079h,032h,0c5h,0fch,008h,0d9h,0c9h	; c192  .y2..x..y2.....

; ----------------------------------------------------------------------
; DATOS ranura_ram: La ranura con RAM en la pagina 0
;   0xc1a1..0xc1a2  (1 bytes)
DATA_ranura_ram:
	defb 000h	; c1a1

; ----------------------------------------------------------------------
; DATOS ranura_prueba: La ranura que se esta probando
;   0xc1a2..0xc1a3  (1 bytes)
DATA_ranura_prueba:
	defb 000h	; c1a2

; ======================================================================
; CODIGO 0xc1a3..0xc1c2  (31 bytes)
; ======================================================================


carga:		; Lee los tres trozos de la cinta y entra en el juego
	di			;c1a3   ; sin interrupciones mientras: la BIOS en la pagina 0
	ld sp,0f000h		;c1a4
	call pone_bios		;c1a7   ; la BIOS en la pagina 0
	call lee_pantalla		;c1aa   ; 12288 bytes en 0x8000
	call pinta_pantalla		;c1ad   ; pinta la pantalla de carga
	call lee_juego_bajo		;c1b0   ; 16128 bytes en 0x8000, que luego bajan a 0x0100
	call baja_el_juego		;c1b3   ; copia a 0x0100 lo leido en 0x8000
	call lee_juego_alto		;c1b6   ; 28672 bytes en 0x4000
	call para_motor		;c1b9   ; apaga el motor de la cinta
	call pone_ram		;c1bc   ; RAM en la pagina 0
	jp 00103h		;c1bf   ; el juego: su entrada, en 0x0103

; ----------------------------------------------------------------------
; DATOS restos_carga: Codigo que nadie llama: otra carga, sin pantalla y con
;   un trozo mas corto
;   0xc1c2..0xc1db  (25 bytes)
DATA_restos_carga:
	defb 0f3h,031h,000h,0f0h,0cdh,07bh,0c0h,0cdh,0e3h,0c1h,0cdh,011h,0c2h,0cdh,0f3h,0c1h	; c1c2  .1...{..........
	defb 0cdh,027h,0c2h,0cdh,068h,0c0h,0c3h,003h,001h	; c1d2  .'..h....

; ======================================================================
; CODIGO 0xc1db..0xc1f3  (24 bytes)
; ======================================================================


lee_pantalla:		; 12288 bytes en 0x8000: la pantalla, ya en el formato del MSX
	ld hl,08000h		;c1db   ; la pantalla, en 0x8000
	ld bc,03000h		;c1de   ; 12288 bytes
	jr $+26		;c1e1   ; busca la cabecera y lee BC bytes en HL
lee_juego_bajo:		; 16128 bytes en 0x8000, que luego bajan a 0x0100
	ld hl,08000h		;c1e3   ; en 0x8000
	ld bc,03f00h		;c1e6   ; 16128 bytes
	jr $+18		;c1e9   ; busca la cabecera y lee BC bytes en HL
lee_juego_alto:		; 28672 bytes en 0x4000: el resto de la parte
	ld hl,04000h		;c1eb   ; en 0x4000
	ld bc,07000h		;c1ee   ; 28672 bytes
	jr $+10		;c1f1   ; busca la cabecera y lee BC bytes en HL

; ----------------------------------------------------------------------
; DATOS restos_lee: Codigo que nadie llama: leeria 16384 bytes en 0x4000
;   0xc1f3..0xc1fb  (8 bytes)
DATA_restos_lee:
	defb 021h,000h,040h,001h,000h,040h,018h,000h	; c1f3  !.@..@..

; ======================================================================
; CODIGO 0xc1fb..0xc222  (39 bytes)
; ======================================================================


lee_bloque:		; Busca la cabecera y lee BC bytes en HL
	push hl			;c1fb   ; guarda HL mientras llama a la BIOS
	push bc			;c1fc   ; guarda BC mientras llama a la BIOS
	call 000e1h		;c1fd   ; BIOS TAPION - Reads the header block after turning the cassette motor on | TAPION: arranca la cinta y busca la cabecera
	pop bc			;c200   ; BC otra vez: TAPIN: lee un byte de la cinta
	pop hl			;c201   ; HL otra vez: TAPIN: lee un byte de la cinta
lee_bloque_1:
	push bc			;c202   ; guarda BC mientras llama a la BIOS
	push hl			;c203   ; guarda HL mientras llama a la BIOS
	call 000e4h		;c204   ; BIOS TAPIN - Reads data from the tape | TAPIN: lee un byte de la cinta
	pop hl			;c207   ; HL otra vez, como en 0xC203
	ld (hl),a			;c208   ; lo guarda donde apunta HL: TAPIN: lee un byte de la cinta
	pop bc			;c209   ; BC otra vez, como en 0xC202
	inc hl			;c20a   ; HL al byte siguiente, para la proxima
	dec bc			;c20b   ; BC, una vuelta menos
	ld a,b			;c20c   ; queda algo en BC?
	or c			;c20d   ; cero si los dos bytes de BC lo son
	jr nz,lee_bloque_1		;c20e   ; no: atras, a 0xC202: TAPIN: lee un byte de la cinta
	ret			;c210   ; fin de lee_bloque
baja_el_juego:		; Copia a 0x0100 lo leido en 0x8000
	call pone_ram		;c211   ; RAM en la pagina 0
	ld hl,08000h		;c214   ; lo que se ha leido
	ld de,00100h		;c217   ; su sitio
	ld bc,03f00h		;c21a   ; 16128 bytes
	ldir		;c21d   ; copia lo que se ha leido en: su sitio
	jp pone_bios		;c21f   ; la BIOS en la pagina 0

; ----------------------------------------------------------------------
; DATOS restos_motor: Codigo que nadie llama: enciende el motor de la cinta
;   0xc222..0xc227  (5 bytes)
DATA_restos_motor:
	defb 03eh,008h,0d3h,0abh,0c9h	; c222

; ======================================================================
; CODIGO 0xc227..0xc22c  (5 bytes)
; ======================================================================


para_motor:		; Apaga el motor de la cinta
	ld a,009h		;c227   ; PC4 a uno: motor parado
	out (0abh),a		;c229   ; al 8255
	ret			;c22b   ; fin de para_motor

; ----------------------------------------------------------------------
; DATOS restos_vdp: Codigo que nadie llama: escribe A en el registro 7 del
;   VDP, el color del borde
;   0xc22c..0xc233  (7 bytes)
DATA_restos_vdp:
	defb 0d3h,099h,03eh,087h,0d3h,099h,0c9h	; c22c

; ======================================================================
; CODIGO 0xc233..0xc25d  (42 bytes)
; ======================================================================


pinta_pantalla:		; Pinta la pantalla de carga: dibujos y colores
	xor a			;c233   ; A a cero, para BDRCLR: borde negro
	ld (0f3ebh),a		;c234   ; BDRCLR: borde negro
	call 00062h		;c237   ; BIOS CHGCLR - Changes the screen colors | CHGCLR: cambia los colores
	ld a,002h		;c23a   ; SCREEN 2
	call 0005fh		;c23c   ; BIOS CHGMOD - Switches to given screen mode | CHGMOD: cambia de pantalla
	call 00041h		;c23f   ; BIOS DISSCR - Inhibits the screen display | DISSCR: apaga la pantalla mientras pinta
	ld hl,08000h		;c242   ; los dibujos de la pantalla
	ld de,00000h		;c245   ; el principio de la VRAM
	ld bc,01800h		;c248   ; 6144 bytes
	call 0005ch		;c24b   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: a la VRAM
	ld hl,09800h		;c24e   ; los colores, detras de los dibujos
	ld de,02000h		;c251   ; la tabla de colores de la VRAM
	ld bc,01800h		;c254   ; 6144 bytes
	call 0005ch		;c257   ; BIOS LDIRVM - Block transfers to VRAM from memory | LDIRVM: de la memoria a la VRAM
	jp 00044h		;c25a   ; BIOS ENASCR - Displays the screen | ENASCR: enciende la pantalla

; ----------------------------------------------------------------------
; DATOS restos_dos: Lo que habia en la memoria al grabar: un trozo del
;   COMMAND.COM del MSX-DOS, version 1.11
;   0xc25d..0xc400  (419 bytes)
DATA_restos_dos:
	defb 0d6h,03eh,001h,032h,019h,0d6h,0c3h,000h,0c3h,03eh,00dh,032h,081h,000h,03ah,038h	; c25d  .>.2.....>.2..:8
	defb 0f3h,0a7h,020h,003h,0cdh,098h,0cbh,0c3h,000h,0c3h,000h,041h,055h,054h,04fh,045h	; c26d  .. ........AUTOE
	defb 058h,045h,043h,042h,041h,054h,000h,00dh,00ah,043h,04fh,04dh,04dh,041h,04eh,044h	; c27d  XECBAT...COMMAND
	defb 020h,076h,065h,072h,073h,069h,06fh,06eh,020h,031h,02eh,031h,031h,00dh,00ah,024h	; c28d   version 1.11..$
	defb 037h,0f5h,03ah,008h,03fh,0b7h,028h,021h,0cdh,096h,00eh,0cdh,057h,00fh,020h,004h	; c29d  7.:.?.(!....W. .
	defb 0e6h,0a0h,020h,009h,0cdh,042h,00fh,028h,004h,0f1h,09fh,018h,091h,0f1h,03fh,09fh	; c2ad  .. ..B.(......?.
	defb 018h,08ch,03ah,008h,03fh,0b7h,0c2h,094h,02bh,0c1h,0afh,021h,0b0h,010h,022h,026h	; c2bd  ..:.?...+..!.."&
	defb 03fh,0c3h,01ch,02ch,0f6h,037h,0f5h,0cdh,0e6h,02ch,020h,0edh,022h,026h,03fh,078h	; c2cd  ?..,.7..., ."&?x
	defb 0b1h,028h,0dah,018h,0d4h,0f6h,037h,0f5h,0cdh,0e6h,02ch,020h,0dch,0d5h,0c5h,07eh	; c2dd  .(....7..., ...~
	defb 0feh,02ch,020h,01dh,023h,022h,026h,03fh,0cdh,0e6h,02ch,020h,017h,022h,026h,03fh	; c2ed  ., .#"&?.., ."&?
	defb 079h,0c1h,0e1h,031h,000h,0d6h,01eh,0ffh,00eh,00eh,0cdh,005h,000h,032h,033h,0d4h	; c2fd  y..1.........23.
	defb 0cdh,072h,0d0h,011h,048h,0d3h,0cdh,08ch,0d0h,021h,016h,0c3h,0e5h,00eh,019h,0cdh	; c30d  .r..H....!......
	defb 005h,000h,032h,032h,0d4h,0c6h,041h,0cdh,07dh,0d0h,03eh,03eh,0cdh,07dh,0d0h,02ah	; c31d  ..22..A.}.>>.}.*
	defb 051h,0d3h,022h,0e2h,0d3h,03ah,019h,0d6h,0b7h,020h,01fh,011h,050h,0d3h,03eh,080h	; c32d  Q."..:... ..P.>.
	defb 012h,00eh,00ah,0cdh,005h,000h,03ah,051h,0d3h,0feh,080h,038h,00ah,03eh,07fh,032h	; c33d  ......:Q...8.>.2
	defb 051h,0d3h,03eh,00dh,032h,0d1h,0d3h,0c3h,0f2h,0c3h,011h,02fh,0d6h,00eh,00fh,0cdh	; c34d  Q.>.2....../....
	defb 005h,000h,0b7h,011h,030h,0d1h,0c2h,0e9h,0cfh,021h,001h,000h,022h,03dh,0d6h,011h	; c35d  ....0....!.."=..
	defb 031h,0d4h,00eh,01ah,0cdh,005h,000h,011h,052h,0d3h,0cdh,0bfh,0c3h,0feh,025h,020h	; c36d  1.......R.....% 
	defb 02eh,0cdh,0bfh,0c3h,0feh,025h,028h,027h,0feh,00dh,028h,023h,0d6h,030h,038h,0eah	; c37d  .....%('..(#.08.
	defb 0feh,00ah,030h,0e6h,087h,021h,01bh,0d6h,085h,06fh,07eh,023h,066h,06fh,0b4h,028h	; c38d  ..0..!...o~#fo.(
	defb 0d9h,07eh,023h,0cdh,0beh,0ceh,028h,0d2h,038h,0d0h,0cdh,0e0h,0c3h,018h,0f2h,0cdh	; c39d  .~#...(.8.......
	defb 0e0h,0c3h,0feh,00dh,020h,0c4h,07bh,0d6h,053h,032h,051h,0d3h,0cdh,0bfh,0c3h,0c3h	; c3ad  .... .{.S2Q.....
	defb 0f2h,0c3h,0e5h,0d5h,0c5h,011h,02fh,0d6h,021h,001h,000h,00eh,027h,0cdh,005h,000h	; c3bd  ....../.!...'...
	defb 0c1h,0d1h,0e1h,0b7h,020h,006h,03ah,031h,0d4h,0feh,01ah,0c0h,0afh,032h,019h,0d6h	; c3cd  .... .:1.....2..
	defb 03eh,00dh,0c9h,0e5h,021h,0d0h,0d3h,0b7h,0edh,052h,0e1h,030h,003h,0feh,00dh,0c0h	; c3dd  >...!....R.0....
	defb 012h,013h,0c3h,07dh,0d0h,0cdh,077h,0d0h,03ah,051h,0d3h,0b7h,020h,00fh,02ah,0e2h	; c3ed  ...}..w.:Q.. .*.
	defb 0d3h,022h,051h	; c3fd

; ----------------------------------------------------------------------
; DATOS ultimo_byte: El byte que falta para cerrar el bloque
;   0xc400..0xc401  (1 bytes)
DATA_ultimo_byte:
	defb 0d3h	; c400
