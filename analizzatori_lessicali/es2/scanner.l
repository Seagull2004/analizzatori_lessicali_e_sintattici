%{
int lvl = 0;
%}

%x COMMENT

%%
--.*          printf("");
\{\-          { lvl++; BEGIN(COMMENT); }
<COMMENT>{
    \-\}      { lvl--; if (lvl == 0) { BEGIN(INITIAL); printf(""); } }
    .|\n      { /* consuma */ }
    \{\-      { lvl++; BEGIN(COMMENT); }
}
