ASM = nasm
LD  = ld

ASMFLAGS = -f elf64 -I../
LDFLAGS  =

all: task2 task3 task4

task2: task2.o
	$(LD) $(LDFLAGS) task2.o -o task2

task3: task3.o
	$(LD) $(LDFLAGS) task3.o -o task3

task4: task4.o
	$(LD) $(LDFLAGS) task4.o -o task4

%.o: %.asm
	$(ASM) $(ASMFLAGS) $< -o $@

clean:
	rm -f *.o task2 task3 task4

.PHONY: all clean
