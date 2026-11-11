CC = iverilog
FLAGS = -Wall -Winfloop
EXE = lab4b.out
SRCS = library.v control.v cpu.v testbench.v

run:
	$(CC) $(FLAGS) -o $(EXE) $(SRCS)
	vvp $(EXE)
	gtkwave tb_dumpfile.vcd waveform.gtkw

clean:
	rm -rf $(EXE)

