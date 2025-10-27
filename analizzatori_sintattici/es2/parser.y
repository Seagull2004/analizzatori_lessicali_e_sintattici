%{
#include <stdio.h> 

int yylex(void);
int yyparse(void);
void yyerror(const char *str) { 
    fprintf(stderr,"errore: %s\n",str);
}
int yywrap() {
    return 1;
} 
int main() { 
    yyparse();
}
%}

%token NUMERO 
%token '+' 
%token '-' 
%token '*' 
%token '/'
%%

input: /* empty */ 
     | input line; 

line : '\n' 
     | exp '\n' { printf("The value is %d \n", $1); }
;


exp: NUMERO { $$ = $1; } 
   | '+' exp exp { $$ = $2 + $3;}
   | '-' exp exp { $$ = $2 - $3;}
   | '*' exp exp { $$ = $2 * $3;}
   | '/' exp exp { $$ = $2 / $3;}
;
