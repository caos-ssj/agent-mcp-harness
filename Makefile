CEREBRO ?= $(HOME)/repos/caos-cerebro-producto
PY ?= $(CEREBRO)/.venv/bin/python
test:
	$(PY) -m pytest -q
eval:
	$(PY) -m agent.evaluate --model $(MODEL) --n 20
