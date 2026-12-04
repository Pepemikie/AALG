CC = cc -std=c99 -Wall -Wextra
CFLAGS = -O3 -g
LDLIBS = -lm
VALGRIND = valgrind -s --leak-check=full --show-leak-kinds=all

PROGRAMS = exercise1 exercise2 exercise3

all: $(PROGRAMS)

permutations.o: permutations.c permutations.h
	$(CC) $(CFLAGS) -c permutations.c

search.o: search.c search.h 
	$(CC) $(CFLAGS) -c search.c

times.o: times.c times.h search.h permutations.h
	$(CC) $(CFLAGS) -c times.c

gen.o: gen.c gen.h
	$(CC) $(CFLAGS) -c gen.c

exercise1: exercise1.c gen.o search.o permutations.o
	$(CC) $(CFLAGS) -o $@ exercise1.c gen.o search.o permutations.o $(LDLIBS)

exercise2: exercise2.c gen.o search.o permutations.o
	$(CC) $(CFLAGS) -o $@ exercise2.c gen.o search.o permutations.o $(LDLIBS)

exercise3: exercise3.c gen.o times.o search.o permutations.o
	$(CC) $(CFLAGS) -o $@ exercise3.c gen.o times.o search.o permutations.o $(LDLIBS)

run1: exercise1
	./exercise1 --keys 20 --max 100 --generator uniform

run2: exercise2
	./exercise2 --size 1 --key 1 --generator uniform --order sorted --method binary

run: run1 run2

valgrind1: exercise1
	$(VALGRIND) ./exercise1 --keys 20 --max 100 --generator uniform

valgrind2: exercise2
	$(VALGRIND) ./exercise2 --size 1 --key 1 --generator uniform --order sorted --method binary

valgrind: valgrind1 valgrind2

experiments: exercise3
	bash run_experiments.sh

graphs:
	gnuplot plot_results.gp

clean:
	rm -f *.o $(PROGRAMS)

.PHONY: all run run1 run2 valgrind valgrind1 valgrind2 experiments graphs clean