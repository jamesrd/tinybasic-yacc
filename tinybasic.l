%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "tinybasic.h"
#include "y.tab.h"
void yyerror(char *);
%}

%%

    /* variables */
[a-z]       {
                yylval.sIndex = *yytext - 'a';
		printf("found var %c\n", *yytext);
                return VAR;
            }

    /* numbers */
[0-9]+      {
                yylval.iValue = atoi(yytext);
		printf("found number %d\n", yylval.iValue);
                return NUMBER;
            }
    /* strings */
\"[^"\n]*["\n] {
        yylval.sValue = strdup(yytext+1);
        if (yylval.sValue[yyleng-2] != '"')
            yyerror("improperly terminated string");
        else
            yylval.sValue[yyleng-2] = 0;
        printf("found '%s'\n", yylval.sValue);
	return STRING;
    }

"print"	    { printf("lex print\n"); return PRINT; }
"let"	    { printf("lex let\n"); return LET; }
"goto"	    return GOTO;

    /* operators */
[-+()=/*] { printf("found op %c\n", *yytext); return *yytext; }
[\n] { printf("found newline\n"); return *yytext; }

    /* skip whitespace */
[ \t]        ;

    /* anything else is an error */
.               {
		    printf("invalid %c\n", *yytext);
		    yyerror("invalid character");
		}

%%

int yywrap(void) {
    return 1;
}
