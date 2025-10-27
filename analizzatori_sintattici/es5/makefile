TARGET = a.out

$(TARGET): parser.tab.c lex.yy.c
	clang parser.tab.c lex.yy.c -ll -o $(TARGET)

parser.tab.c parser.tab.h: parser.y
	bison -d parser.y

lex.yy.c: scanner.l parser.tab.h
	flex scanner.l

run: $(TARGET)
	./$(TARGET) < test.java

clean:
	rm -f $(TARGET) parser.tab.c parser.tab.h lex.yy.c

