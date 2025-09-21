%{
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include "tinybasic.h"

    nodeType *opr(int oper, int nops, ...);
    nodeType *t_opr(char *t);
    void yyerror(char *);
    void yywarn(const char *, ...);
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
       line_list { exit(0); }
       ;

line_list:
    line { t_opr("line-list line"); }
    | line_list line { t_opr("line-list lines"); }
    ;

line:
    NUMBER statement '\n' { t_opr("line"); }
    ;

immediate:
    statement '\n'	    { ex($1); freeNode($1); } 
    ;

statement:
	 PRINT expr_list  { $$ = t_opr("print"); }
	 | IF expression RELOP expression THEN statement { $$ = t_opr("if"); }
	 | GOTO expression { $$ = t_opr("goto"); }
	 | INPUT var_list { $$ = t_opr("input"); }
	 | LET VAR '=' expression { $$ = t_opr("let"); }
	 | GOSUB expression { $$ = t_opr("gosub"); }
	 | RETURN { $$ = t_opr("return"); }
	 | CLEAR { $$ = t_opr("clear"); }
	 | LIST { $$ = t_opr("list"); }
	 | RUN { $$ = t_opr("run"); }
	 | END { $$ = t_opr("end"); }
	 ;

expr_list:
	 STRING			{ $$ = t_opr("string"); }
	 | expression		{ $$ = t_opr("expression"); }
	 | expr_list STRING     { $$ = t_opr("ex list string"); } // TODO
	 | expr_list expression { $$ = t_opr("ex list expression"); } // TODO
	 ;

var_list:
       VAR		{ $$ = t_opr("var"); } // TODO
       | var_list VAR	{ $$ = t_opr("var list var"); } // TODO 
       ;


expression:
	  term			    { $$ = $1; }
	  | term '+' term	    { $$ = t_opr("add"); }
	  | term '-' term	    { $$ = t_opr("subtract"); }
	  ;

term:
    factor			{ $$ = $1; }
    | factor '*' factor		{ $$ = t_opr("mult"); }
    | factor '/' factor		{ $$ = t_opr("divide"); }
    ;

factor:
      VAR			{ $$ = t_opr("var"); }
      | NUMBER			{ $$ = t_opr("number"); }
      | '(' expression ')'	{ $$ = $2; }
      ;

%%

nodeType *con(int value) {
    nodeType *p;

    /* allocate node */
    if ((p = malloc(sizeof(nodeType))) == NULL)
        yyerror("out of memory");

    /* copy information */
    p->type = typeCon;
    p->con.value = value;

    return p;
}

nodeType *id(int i) {
    nodeType *p;

    /* allocate node */
    if ((p = malloc(sizeof(nodeType))) == NULL)
        yyerror("out of memory");

    /* copy information */
    p->type = typeId;
    p->id.i = i;

    return p;
}

nodeType *opr(int oper, int nops, ...) {
    va_list ap;
    nodeType *p;
    int i;

    /* allocate node, extending op array */
    if ((p = malloc(sizeof(nodeType) + (nops-1) * sizeof(nodeType *))) == NULL)
        yyerror("out of memory");

    /* copy information */
    p->type = typeOpr;
    p->opr.oper = oper;
    p->opr.nops = nops;
    va_start(ap, nops);
    for (i = 0; i < nops; i++)
        p->opr.op[i] = va_arg(ap, nodeType*);
    va_end(ap);
    return p;
}

void freeNode(nodeType *p) {
    int i;

    if (!p) return;
    if (p->type == typeOpr) {
        for (i = 0; i < p->opr.nops; i++)
            freeNode(p->opr.op[i]);
    }
    free (p);
}
nodeType *t_opr(char *t) {
    printf("matched: %s\n", t);
    return malloc(sizeof(nodeType));
}

void yywarn(const char *s, ...) {
    va_list values;
    char buffer[256];
    va_start(values, s);
    vsnprintf(buffer, 256, s, values);
    va_end(values);
    fprintf(stderr, "%s\n", buffer);
}

void yyerror(char *s) {
    fprintf(stderr, "%s\n", s);
}

int main(void) {
    yyparse();
    return 0;
}
