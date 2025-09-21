%{
#include <stdio.h>
#include "tinybasic.h"

    nodeType *opr(char *t);
    void yyerror(char *);
    int yylex(void);
    int sym[26];
%}

%union {
    int iValue;                 /* integer value */
    char sIndex;                /* symbol table index */
    char* sValue;		/* string value */
    nodeType *nPtr;             /* node pointer */
};

%token NUMBER VAR STRING RELOP
%token PRINT IF THEN GOTO INPUT LET GOSUB RETURN CLEAR LIST RUN END
%left '+' '-'
%left '*' '/'

%type <nPtr> factor term expression expr_list var_list line statement

%%

program:
       line_list { printf("PROGRAM line\n"); }
       | immediate { printf("PROGRAM immediate\n"); }
       ;

line_list:
    line { opr("line-list line"); }
    | line_list line { opr("line-list lines"); }
    ;

line:
    NUMBER statement '\n' { opr("line"); } // TODO - store line
    ;

immediate:
    statement '\n'	    { opr("immediate\n"); } // TODO - execute
    ;

statement:
	 PRINT expr_list  { $$ = opr("print"); }
	 | IF expression RELOP expression THEN statement { $$ = opr("if"); }
	 | GOTO expression { $$ = opr("goto"); }
	 | INPUT var_list { $$ = opr("input"); }
	 | LET VAR '=' expression { $$ = opr("let"); }
	 | GOSUB expression { $$ = opr("gosub"); }
	 | RETURN { $$ = opr("return"); }
	 | CLEAR { $$ = opr("clear"); }
	 | LIST { $$ = opr("list"); }
	 | RUN { $$ = opr("run"); }
	 | END { $$ = opr("end"); }
	 ;

expr_list:
	 STRING			{ $$ = opr("string"); }
	 | expression		{ $$ = opr("expression"); }
	 | expr_list STRING     { $$ = opr("ex list string"); } // TODO
	 | expr_list expression { $$ = opr("ex list expression"); } // TODO
	 ;

var_list:
       VAR		{ $$ = opr("var"); } // TODO
       | var_list VAR	{ $$ = opr("var list var"); } // TODO 
       ;


expression:
	  term			    { $$ = $1; }
	  | term '+' term	    { $$ = opr("add"); }
	  | term '-' term	    { $$ = opr("subtract"); }
	  ;

term:
    factor			{ $$ = $1; }
    | factor '*' factor		{ $$ = opr("mult"); }
    | factor '/' factor		{ $$ = opr("divide"); }
    ;

factor:
      VAR			{ $$ = opr("var"); }
      | NUMBER			{ $$ = opr("number"); }
      | '(' expression ')'	{ $$ = $2; }
      ;

%%

nodeType *opr(char *t) {
    printf("matched: %s\n", t);
    return malloc(sizeof(nodeType));
}

void yyerror(char *s) {
    fprintf(stderr, "%s\n", s);
}

int main(void) {
    yyparse();
    return 0;
}
