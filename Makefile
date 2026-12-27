# Ulises (Opera Soft, 1989, MSX, cinta) - desensamblado
#
# Una cinta con el nombre, un BIN (el cargador), la pantalla y el juego en dos trozos. Cada listado va en las direcciones donde se ejecuta.
#
# El orden: sacar los bloques -> trazar, juntar las notas y generar los listados -> reensamblar, volver a montar la cinta y comprobar que
# sale byte a byte -> lo que el reensamblado NO cubre.
# La cinta no se distribuye: hace falta en la raiz, ulises.tsx.

SHA = 4f50cfd7b0be98f16f1162661dcd96ffa788cb5d7d4e94b97bacf171526df134
CARAS = ulises.tsx
SRC  = src
W    = work
WORK = work
PY  ?= python3
PYIMG ?= /c/Users/Antxiko/AppData/Local/Programs/Python/Python313/python.exe
MSX_BIOS ?= C:/Users/Antxiko/Documents/openMSX/share/systemroms/vg8020_basic-bios1.rom
SALIDA ?= work/web
export MSX_BIOS W

MODS = cargador juego
ORG_cargador = 0xC000
TAM_cargador = 0x401
TIT_cargador = ULISES - MSX (Opera Soft) - el cargador
ORG_juego = 0x0100
TAM_juego = 0xAF00
TIT_juego = ULISES - MSX (Opera Soft) - el juego

.PHONY: all cinta trace listado verify sanity densidad test test_juego imagenes gif sonidos

all: listado verify sanity

$(CARAS):
	@echo " Falta $@, y este repositorio NO la distribuye. Es Ulises (Opera Soft, 1989) para MSX, en cinta (.tsx)."
	@echo "     sha256: $(SHA)"
	@false

cinta: $(W)/.cinta
$(W)/.cinta: $(CARAS) tools/monta_cinta.py tools/tsx_parse.py
	@echo "$(SHA)  $(CARAS)" | shasum -a 256 -c -
	@mkdir -p $(W)/cinta
	@$(PY) tools/tsx_parse.py $(CARAS) $(W)/cinta > $(W)/cinta/bloques.txt
	@$(PY) tools/monta_cinta.py prepara
	@touch $@

$(W)/%.trace.json: $(W)/.cinta $(SRC)/%.entries $(SRC)/%.nocode tools/z80trace.py
	$(PY) tools/z80trace.py $(W)/$*.raw $(ORG_$*) $(SRC)/$*.entries $(W)/$* $(SRC)/$*.nocode

trace: $(MODS:%=$(W)/%.trace.json)

# Las notas de cada listado, de lo escrito a mano (src/*.mano y src/variables.txt).
$(W)/.notas: $(wildcard $(SRC)/*.mano) $(SRC)/variables.txt $(SRC)/valores.json $(MODS:%=$(W)/%.trace.json) tools/anota.py tools/contexto.py tools/valores.py
	$(PY) tools/anota.py
	@touch $@

$(SRC)/%.notes: $(W)/.notas ;

$(SRC)/%.asm: $(W)/%.trace.json $(SRC)/%.notes tools/mkasm.py
	$(PY) tools/mkasm.py $(W)/$*.raw $(ORG_$*) $(W)/$*.trace.json $(SRC)/$*.notes tools/msx.sym $@ "$(TIT_$*)"

.PRECIOUS: $(W)/%.trace.json $(SRC)/%.notes

listado: $(MODS:%=$(SRC)/%.asm)

# La prueba que decide si el desensamblado es fiable: los listados dan los ficheros, y la cinta.
verify: listado
	@mkdir -p $(W)/monta
	@for m in $(MODS); do sh tools/verify_build.sh $(SRC)/$$m.asm $(W)/$$m.raw - sin $(W)/monta || exit 1; done
	@echo "== la cinta, montada con lo reensamblado =="
	@$(PY) tools/monta_cinta.py monta $(W)/monta

# Lo que el reensamblado NO puede cazar: que unos datos se esten leyendo como codigo, o que un byte no este explicado.
sanity: listado
	@$(foreach m,$(MODS),echo "================ $(m)"; \
	  $(PY) tools/check_trace.py $(W)/$(m).trace.json $(SRC)/$(m).nocode && \
	  JUEGO=$(m) $(PY) tools/check_datos_como_codigo.py $(W) $(SRC) && \
	  $(PY) tools/check_entradas.py $(SRC)/$(m).entries $(SRC)/$(m).notes $(SRC)/$(m).nocode && \
	  $(PY) tools/check_notas.py $(SRC)/$(m).notes $(SRC)/$(m).asm && \
	  $(PY) tools/valida_c.py $(SRC)/$(m).asm $(SRC)/$(m).notes && \
	  JUEGO=$(m) ORG=$(ORG_$(m)) TAM=$(TAM_$(m)) $(PY) tools/presupuesto.py $(W) $(SRC) || exit 1;)

densidad:
	@for m in $(MODS); do echo "== $$m"; $(PY) tools/densidad.py $(SRC)/$$m.asm; done

test:
	@$(PY) -m unittest tests.test_listado -v

# ---------------------------------------------------------------------------
# Lo que sale de leer y ejecutar la cinta. Necesitan PIL, numpy y lameenc (PYIMG) y, menos las imagenes, la BIOS de un MSX1.
# ---------------------------------------------------------------------------
test_juego:
	$(PYIMG) -m unittest tests.test_juego -v

imagenes:
	$(PYIMG) tools/imagenes.py $(SALIDA)/imagenes

gif:
	$(PYIMG) tools/escenas.py $(SALIDA)/gif

sonidos:
	$(PYIMG) tools/sonidos.py $(SALIDA)/audio


JEKYLL ?= C:/msys64/mingw64/bin/ruby C:/msys64/mingw64/bin/jekyll
web:
	python3 tools/jekyll.py docs
	python3 tools/make_web.py docs/imagenes docs/index.html en
	python3 tools/make_web.py docs/imagenes docs/es/index.html es
	rm -rf $(WORK)/_site
	$(JEKYLL) build -s docs -d $(WORK)/_site
	python3 tools/check_enlaces.py $(WORK)/_site

.PHONY: web
