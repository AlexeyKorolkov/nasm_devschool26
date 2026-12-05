all: task1 task2

task1: task1.o
	ld task1.o -o task1

task1.o: task1.asm
	nasm -f elf64 task1.asm -o task1.o

task2: task2.o
	ld task2.o -o task2

task2.o: task2.asm
	nasm -f elf64 task2.asm -o task2.o

clean:
	rm -f *.o task1 task2

run: all
	./task1
	./task2
