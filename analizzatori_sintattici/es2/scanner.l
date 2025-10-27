%{
#include "parser.tab.h"
#include <stdio.h>
%}
%%
[ \t]    {}
[0-9]+   { yylval = atoi(yytext); return NUMERO; }
[+*/-]   { return *yytext; }
\n       { return *yytext; }
%%
