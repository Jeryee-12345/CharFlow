.PHONY: all firmware check fpga clean
all: check
firmware:
	$(MAKE) -C firmware
check:
	./scripts/build_sim.sh
fpga:
	python3 scripts/build_fpga.py
clean:
	$(MAKE) -C firmware clean
	rm -rf build
