CEREBRO ?= $(HOME)/repos/caos-cerebro-producto
PY ?= $(CEREBRO)/.venv/bin/python
export CEREBRO_DIR := $(CEREBRO)
test:
	$(PY) -m pytest -q
eval:
	$(PY) -m agent.evaluate --model $(MODEL) --n 20
calibrate:
	$(PY) -m agent.calibrate
