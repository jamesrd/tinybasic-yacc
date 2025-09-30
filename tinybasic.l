%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include "tinybasic.h"
#include "y.tab.h"
void yyerror(char *);
void yywarn(const char *, ...);
%}

%option yylineno
%%

    /* variables */
[a-z]       {
                yylval.sIndex = *yytext - 'a';
		yywarn("found var %c", *yytext);
                return VAR;
            }

    /* numbers */
[0-9]+      {
                yylval.iValue = atoi(yytext);
		yywarn("found number %d", yylval.iValue);
                return NUMBER;
            }
    /* strings */
\"[^"\n]*["\n] {
        yylval.sValue = strdup(yytext+1);
        if (yylval.sValue[yyleng-2] != '"')
            yyerror("improperly terminated string");
        else
            yylval.sValue[yyleng-2] = 0;
        yywarn("found '%s'", yylval.sValue);
	return STRING;
    }

"print"	    return PRINT;
"if"	    return IF;
"then"	    return THEN;
"goto"	    return GOTO;
"input"	    return INPUT;
"let"	    return LET;
"end"	    return END;
"<="	    return LE;
">="	    return GE;
"<>"	    return NEQ;
"=="	    return EQ;

    /* operators */
[-+()=/*<>] { yywarn("found op %c", *yytext); return *yytext; }

    /* comparison operators */


[\n] { yywarn("found newline"); return *yytext; }

    /* skip whitespace */
[ \t]        ;

    /* anything else is an error */
.               {
		    yyerror("invalid character");
		}

%%

int yywrap(void) {
    return 1;
}
