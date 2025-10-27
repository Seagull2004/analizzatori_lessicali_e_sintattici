%{
#include "parser.tab.h"
#include <stdlib.h>
#include <string.h>
%}

%%
"if"                   { return IF; }
"else"                 { return ELSE; }
"while"                { return WHILE; }
"="                    { return EQ; }
"+="                   { return PLUS_EQ; }
[\+\*\/\-\(\)\{\}\;]   { return *yytext; }
[0-9]+                 { yylval.num = atoi(yytext); return NUM; }
[a-zA-Z_][a-zA-Z0-9_]* { yylval.id = strdup(yytext); return ID; }
[ \t\n\r]+             { /* ignora spazi */ }
.                      { printf("Carattere sconosciuto: %s\n", yytext); }
%%

int yywrap() { return 1; }
