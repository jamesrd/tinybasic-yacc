LEX=flex
# using bison instead of yacc.
YACC=bison
# -d generates the header file, -b tells bison to use the y prefix,
# i.e. y.tab.h for compatibility with yacc.
YFLAGS=-d -b y
CFLAGS=-g

# interpreter: interpreter.c lex.yy.c tinybasic.c
# compiler: compiler.c lex.yy.c tinybasic.c
# graph: graph.c lex.yy.c tinybasic.c

tbc: tbc.c lex.yy.c tinybasic.c common.c

lex.yy.c: tinybasic.l
	$(LEX) $^

tinybasic.c: tinybasic.y

clean:
	-rm {tinybasic,y}.tab.[ch] lex.yy.c tinybasic.c *.o tinybasic tbc
