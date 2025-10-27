%{
#include <stdio.h>
#include "parser.tab.h"
%}
%%
[ \t]    {}
[0-9]+   { yylval = atoi(yytext); return NUMERO; }
[+*/-]   { return *yytext; }
\n       { return *yytext; }
%%
