%option noyywrap

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define NHASH 9997
#define MULT  31

typedef struct sym {
    char *name;
    int count;
} sym;

sym symtab[NHASH];

unsigned symhash(char *sym)
{
    unsigned int hash = 0;
    unsigned c;

    while ((c = *sym++))
        hash = hash * MULT + tolower(c);   /* <-- cambio clave */

    return hash % NHASH;
}

sym *lookup(char *sym)
{
    unsigned int h = symhash(sym);
    int scount = NHASH;

    while (scount--) {
        if (!symtab[h].name) {
            symtab[h].name = strdup(sym);
            symtab[h].count = 0;
            return &symtab[h];
        }
        if (strcasecmp(symtab[h].name, sym) == 0)
            return &symtab[h];

        h = (h + 1) % NHASH;
    }

    fprintf(stderr, "Symbol table overflow\n");
    exit(1);
}

%}

WORD   [A-Za-z]+

%%

{WORD} {
            sym *s = lookup(yytext);
            s->count++;
        }

.|\n     { /* ignorar */ }

%%

int main(void)
{
    yylex();

    for (int i = 0; i < NHASH; i++)
        if (symtab[i].name)
            printf("%s: %d\n", symtab[i].name, symtab[i].count);

    return 0;
}
