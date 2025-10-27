%{
// PROLOGO
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
void yyerror(const char *s);

typedef struct Node {
    char* label;
    struct Node* left;
    struct Node* right;
} Node;

Node* createNode(const char* label, Node* left, Node* right);
void printTree(Node* node, int indent);
Node* root = NULL;
%}
// DEFINIZIONI

%union {
    char* id;
    int num;
    struct Node* node;
}

%token <id> ID
%token <num> NUM
%token IF ELSE WHILE
%token EQ PLUS_EQ
%token ';'
%token '+' 
%token '-' 
%token '*' 
%token '/' 
%token '(' 
%token ')' 
%token '}' 
%token '{'
%type <node> input stmt expr block ifstmt whilestmt assign incr

%%
input:
      /* empty */ { $$ = NULL; }
    | input stmt  {
                     if ($1 == NULL)
                         $$ = $2;
                     else
                         $$ = createNode("seq", $1, $2);
                     root = $$;
                  }
;


stmt:
      ifstmt                     { $$ = $1; }
    | block                      { $$ = $1; }
    | whilestmt                  { $$ = $1; }
    | assign ';'                 { $$ = $1; }
    | incr ';'                   { $$ = $1; }
;

assign:
      ID EQ expr                 { $$ = createNode("=", createNode($1, NULL, NULL), $3); }
;

incr:
      ID PLUS_EQ expr            { $$ = createNode("+=", createNode($1, NULL, NULL), $3); }
;

ifstmt:
      IF '(' expr ')' stmt
        { $$ = createNode("if", $3, $5); }
    | IF '(' expr ')' stmt ELSE stmt
        { $$ = createNode("if-else", createNode("cond", $3, NULL), createNode("branches", $5, $7)); }
;

whilestmt:
      WHILE '(' expr ')' stmt
        { $$ = createNode("while", $3, $5); }
;

block:
      '{' input '}'
        {
            if ($2)
                $$ = createNode("block", $2, NULL);
            else
                $$ = createNode("block", createNode("(empty)", NULL, NULL), NULL);
        }
;


expr:
      NUM                        { char buf[32]; sprintf(buf, "%d", $1); $$ = createNode(buf, NULL, NULL); }
    | ID                         { $$ = createNode($1, NULL, NULL); }
    | expr '+' expr              { $$ = createNode("+", $1, $3); }
    | expr '-' expr              { $$ = createNode("-", $1, $3); }
    | expr '*' expr              { $$ = createNode("*", $1, $3); }
    | expr '/' expr              { $$ = createNode("/", $1, $3); }
    | '(' expr ')'               { $$ = $2; }
;

%%

void yyerror(const char* s) {
    fprintf(stderr, "Errore sintattico: %s\n", s);
}

Node* createNode(const char* label, Node* left, Node* right) {
    Node* n = (Node*)malloc(sizeof(Node));
    n->label = strdup(label);
    n->left = left;
    n->right = right;
    return n;
}

void printTree(Node* node, int indent) {
    if (!node) {
        for (int i = 0; i < indent; i++) printf("  ");
        printf("(null)\n");
        return;
    }
    for (int i = 0; i < indent; i++) printf("  ");
    printf("%s\n", node->label);
    if (node->left || node->right) {
        printTree(node->left, indent + 1);
        printTree(node->right, indent + 1);
    }
}


int main() {
    yyparse();
    printf("\n--- Albero sintattico completo ---\n");
    printTree(root, 0);
    return 0;
}
