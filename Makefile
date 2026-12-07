# Atajos para correr Prophet sobre los escenarios. Uso: make <objetivo>
# Los resultados quedan en corridas/<objetivo>/ (resumen.txt, prophet.log, fixed-N, fixed-N.diff).

CORRER := ./scripts/correr.sh
MODELO := -feature-para /prophet-gpl/crawler/para-all.out

.PHONY: ayuda imagen off-by-one bresenham inih-sin-modelo inih-modelo todo limpiar

ayuda:
	@echo "Objetivos:"
	@echo "  make imagen           descarga la imagen rshariffdeen/prophet (~3 GB, una sola vez)"
	@echo "  make off-by-one       ejemplo de los autores, C            (< 1 min)"
	@echo "  make bresenham        ejemplo de los autores, C++          (~2 min)"
	@echo "  make inih-sin-modelo  inih sin el modelo (orden de SPR)    (~1,5 min)"
	@echo "  make inih-modelo      inih con el modelo aprendido         (~1,5 a 10 min)"
	@echo "  make todo             todas las anteriores"
	@echo "  make limpiar          borra corridas/"

imagen:
	docker pull --platform linux/amd64 rshariffdeen/prophet

off-by-one:
	$(CORRER) off-by-one $@ -consider-all -first-n-loc 200 $(MODELO)

bresenham:
	$(CORRER) bresenham $@ -cpp -consider-all -first-n-loc 200 $(MODELO)

inih-sin-modelo:
	$(CORRER) inih $@ -first-n-loc 200

inih-modelo:
	$(CORRER) inih $@ -first-n-loc 200 $(MODELO)

todo:
	-$(MAKE) off-by-one
	-$(MAKE) bresenham
	-$(MAKE) inih-sin-modelo
	-$(MAKE) inih-modelo

limpiar:
	rm -rf corridas
