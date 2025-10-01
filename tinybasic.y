%{
#include <stdio.h>
#include <stdlib.h>
#include <stdarg.h>
#include "tinybasic.h"

extern int yylineno;
nodeType *opr(int oper, int nops, ...);
nodeType *id(int i);
nodeType *con(int value);
nodeType *str(char *value);
void freeNode(nodeType *p);
int addLine(nodeType *p);
int addVariable(int v);
void done();
nodeType *t_opr(char *t);
void yyerror(char *);
void yywarn(const char *, ...);
int yylex(void);
int sym[26];
int showWarnings;
%}

%union {
    int iValue;                 /* integer value */
    char sIndex;                /* symbol table index */
    char* sValue;		/* string value */
    nodeType *nPtr;             /* node pointer */
};

%token <iValue> NUMBER 
%token <sIndex> VAR 
%token <sValue> STRING
%token PRINT IF THEN GOTO INPUT LET GOSUB RETURN CLEAR LIST RUN END GE LE NEQ EQ
%left '+' '-'
%left '*' '/'
%left '<' '>'
%nonassoc UMINUS

%type <nPtr> factor term expression 
%type <nPtr> expr_list var_list line 
%type <nPtr> statement relop relexpr

%%

program:
       line_list { done(); }
       ;

line_list:
    line_list line { addLine($2); }
    | /* null */
    ;

line:
    NUMBER statement '\n' { $$ = opr('l', 2, con($1), $2); }
    ;

statement:
	 PRINT expr_list  { $$ = opr(PRINT, 1, $2); }
	 | IF relexpr THEN statement { $$ = opr(IF, 2, $2, $4); }
	 | GOTO expression { $$ = opr(GOTO, 1, $2); }
	 | INPUT var_list { $$ = opr(INPUT, 1, $2); }
	 | LET VAR '=' expression { $$ = opr(LET, 2, id($2), $4); }
    /* skipping gosub for now
	 | GOSUB expression { $$ = t_opr("gosub"); }
	 | RETURN { $$ = t_opr("return"); }
	 */
    /* interpreter commands, focusing on compiler for now
	 | CLEAR { $$ = t_opr("clear"); }
	 | LIST { $$ = t_opr("list"); }
	 | RUN { $$ = t_opr("run"); }
	 */
	 | END { $$ = opr(END, 0); }
	 ;

expr_list:
	 STRING			{ $$ = str($1); }
	 | expression		{ $$ = $1; }
	 | expr_list STRING     { $$ = opr('f', 2, $1, str($2)); } // TODO
	 | expr_list expression { $$ = opr('f', 2, $1, $2); } // TODO
	 ;

var_list:
       VAR		{ $$ = id($1); }
       | var_list VAR	{ $$ = opr('v', 2, $1, id($2)); } // TODO 
       ;

relexpr:
       expression relop expression { $$ = opr('c', 3, $1, $2, $3); }
       ;

relop:
     LE		{ $$ = opr(LE, 0); }
     | GE	{ $$ = opr(GE, 0); }
     | NEQ	{ $$ = opr(NEQ, 0); }
     | EQ	{ $$ = opr(EQ, 0); }
     | '<'	{ $$ = opr('<', 0); }
     | '>'	{ $$ = opr('>', 0); }
     ;


expression:
	  term			    { $$ = $1; }
	  | '-' expression %prec UMINUS	{ $$ = opr(UMINUS, 1, $2); }
	  | term '+' term	    { $$ = opr('+', 2, $1, $3); }
	  | term '-' term	    { $$ = opr('-', 2, $1, $3); }
	  ;

term:
    factor			{ $$ = $1; }
    | factor '*' factor		{ $$ = opr('*', 2, $1, $3); }
    | factor '/' factor		{ $$ = opr('/', 2, $1, $3); }
    ;

factor:
      VAR			{ $$ = id($1); }
      | NUMBER			{ $$ = con($1); }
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

nodeType *str(char *value) {
    nodeType *p;

    if ((p = malloc(sizeof(nodeType))) == NULL)
    yyerror("out of memory");
    p->type = typeStr;
    p->str.value = value;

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
    addVariable(i);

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
    if(!showWarnings) return;

    va_list values;
    char buffer[256];
    va_start(values, s);
    vsnprintf(buffer, 256, s, values);
    va_end(values);
    fprintf(stderr, "%s\n", buffer);
}

void yyerror(char *s) {
    fprintf(stderr, "line %d: %s\n", yylineno, s);
}
