%token NUMBER VAR STRING RELOP
%token PRINT IF THEN GOTO INPUT LET GOSUB RETURN CLEAR LIST RUN END
%left '+' '-'
%left '*' '/'

%{
    void yyerror(char *);
    int yylex(void);
    int sym[26];
%}

%%

line:
    NUMBER statement '\n' { printf("%d\n", $1); } // TODO - store line
    | statement '\n'	    { printf("immediate\n"); } // TODO - execute
    ;

statement:
	 PRINT expr_list  { $$ = $1 } // TODO
	 | IF expression RELOP expression THEN statement
	 | GOTO expression
	 | INPUT var_list
	 | LET VAR '=' expression { sym[$1] = $3; }
	 | GOSUB expression
	 | RETURN
	 | CLEAR
	 | LIST
	 | RUN
	 | END
	 ;

expr_list:
	 STRING			{ $$ = $1 }
	 | expression		{ $$ = $1 }
	 | expr_list STRING     { $$ = $1 } // TODO
	 | expr_list expression { $$ = $1 } // TODO
	 ;

var_list:
       VAR		{ $$ = sym[$1]; } // TODO
       | var_list VAR	{ $$ = sym[$1]; } // TODO 
       ;


expression:
	  term			    { $$ = $1; }
	  | term '+' term	    { $$ = $1 + $3; }
	  | term '-' term	    { $$ = $1 - $3; }
	  ;

term:
    factor			{ $$ = $1; }
    | factor '*' factor		{ $$ = $1 * $3; }
    | factor '/' factor		{ $$ = $1 / $3; }
    ;

factor:
      VAR			{ $$ = sym[$1]; }
      | NUMBER			{ $$ = $1; }
      | '(' expression ')'	{ $$ = $2; }
      ;

%%

void yyerror(char *s) {
    fprintf(stderr, "%s\n", s);
}

int main(void) {
    yyparse();
    return 0;
}
