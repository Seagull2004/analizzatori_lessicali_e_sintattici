%{
/* PROLOGO */
#include <stdio.h>
#include <stdlib.h>
#include <string.h>

extern int yylex();
extern int yyparse();
void yyerror(const char *s);

typedef struct Node {
    char* label;
    struct Node* sibling;
    struct Node* child;
} Node;

Node* createNode(const char* label, Node* sibling, Node* child);
void printTree(Node* node, int indent);
Node* root = NULL;
%}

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
%token '{'
%token '}'
%type <node> input stmt expr block ifstmt whilestmt assign incr

%%

input:
      /* empty */           { $$ = NULL; }
    | input stmt            {
            if ($1 == NULL) {
                $$ = $2;
            } else {
                Node* t = $1;
                while (t->sibling) t = t->sibling;
                t->sibling = $2;
                $$ = $1;
            }
            root = $$;
        }
;

stmt:
      ifstmt                { $$ = $1; }
    | block                 { $$ = $1; }
    | whilestmt             { $$ = $1; }
    | assign ';'            { $$ = $1; }
    | incr ';'              { $$ = $1; }
;

assign:
      ID EQ expr            {
            /* "=" -> child: ID -> expr */
            Node* left = createNode($1, NULL, NULL);
            left->sibling = $3;
            $$ = createNode("=", NULL, left);
            free($1); /* liberiamo la stringa presa dal lexer (evitiamo leak duplicati) */
        }
;

incr:
      ID PLUS_EQ expr       {
            Node* left = createNode($1, NULL, NULL);
            left->sibling = $3;
            $$ = createNode("+=", NULL, left);
            free($1);
        }
;

ifstmt:
      IF '(' expr ')' stmt  {
            Node* cond = $3;
            cond->sibling = $5;
            $$ = createNode("if", NULL, cond);
        }
    | IF '(' expr ')' stmt ELSE stmt {
            Node* cond = $3;
            Node* then_stmt = $5;
            Node* else_stmt = $7;
            /* append then -> else */
            Node* t = then_stmt;
            while (t->sibling) t = t->sibling;
            t->sibling = else_stmt;
            cond->sibling = then_stmt;
            $$ = createNode("if-else", NULL, cond);
        }
;

whilestmt:
      WHILE '(' expr ')' stmt {
            Node* cond = $3;
            cond->sibling = $5;
            $$ = createNode("while", NULL, cond);
        }
;

block:
      '{' input '}' {
            if ($2)
                $$ = createNode("block", NULL, $2);
            else
                $$ = createNode("block", NULL, createNode("(empty)", NULL, NULL));
        }
;

expr:
      NUM                   {
            char buf[32];
            sprintf(buf, "%d", $1);
            $$ = createNode(buf, NULL, NULL);
        }
    | ID                    { $$ = createNode($1, NULL, NULL); free($1); }
    | expr '+' expr         {
            Node* left = $1;
            Node* right = $3;
            left->sibling = right;
            $$ = createNode("+", NULL, left);
        }
    | expr '-' expr         {
            Node* left = $1;
            Node* right = $3;
            left->sibling = right;
            $$ = createNode("-", NULL, left);
        }
    | expr '*' expr         {
            Node* left = $1;
            Node* right = $3;
            left->sibling = right;
            $$ = createNode("*", NULL, left);
        }
    | expr '/' expr         {
            Node* left = $1;
            Node* right = $3;
            left->sibling = right;
            $$ = createNode("/", NULL, left);
        }
    | '(' expr ')'          { $$ = $2; }
;

%%

void yyerror(const char* s) {
    fprintf(stderr, "Errore sintattico: %s\n", s);
}

Node* createNode(const char* label, Node* sibling, Node* child) {
    Node* n = (Node*)malloc(sizeof(Node));
    n->label = strdup(label);
    n->sibling = sibling;
    n->child = child;
    return n;
}

void printTree(Node* node, int indent) {
    for (Node* cur = node; cur != NULL; cur = cur->sibling) {
        for (int i = 0; i < indent; i++) printf("  ");
        printf("%s\n", cur->label);
        if (cur->child) printTree(cur->child, indent + 1);
    }
}

int main() {
    if (yyparse() == 0) {
        printf("\n--- Albero sintattico completo ---\n");
        printTree(root, 0);
    } else {
        fprintf(stderr, "Parsing fallito.\n");
    }
    return 0;
}

