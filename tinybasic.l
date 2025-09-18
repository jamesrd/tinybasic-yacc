%{
#include <stdlib.h>
#include "y.tab.h"
void yyerror(char *);
%}

%%

    /* variables */
[a-z]       {
                yylval = *yytext - 'a';
                return VAR;
            }

    /* numbers */
[0-9]+      {
                yylval = atoi(yytext);
                return NUMBER;
            }
    /* strings */
".*"	    {
		yylval = yytext;
		return STRING;
	    }

    /* operators */
[-+()=/*\n] { return *yytext; }

    /* skip whitespace */
[ \t]        ;

    /* anything else is an error */
.               yyerror("invalid character");

%%

int yywrap(void) {
    return 1;
}
