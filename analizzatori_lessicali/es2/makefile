a.out: lex.yy.c
	clang lex.yy.c -ll

lex.yy.c: scanner.l
	flex scanner.l
	
run: a.out
	./a.out < test.hs

clean:
	rm a.out lex.yy.c


