%option noyywrap

%{
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <ctype.h>

#define NHASH 101
#define MULT  31

struct sym {
    char *name;
    int count;
    struct sym *next;
};

struct sym *symtab[NHASH];

unsigned symhash(char *sym)
{
    unsigned int hash = 0;
    unsigned c;

    while ((c = *sym++))
        hash = hash * MULT + tolower(c);

    return hash % NHASH;
}

struct sym *lookup(char *sym)
{
    unsigned int h = symhash(sym);
    struct sym *sp = symtab[h];

    while (sp) {
        if (strcasecmp(sp->name, sym) == 0)
            return sp;
        sp = sp->next;
    }

    sp = malloc(sizeof(struct sym));
    sp->name = strdup(sym);
    sp->count = 0;
    sp->next = symtab[h];
    symtab[h] = sp;

    return sp;
}
%}

WORD   [A-Za-z]+

%%

{WORD} {
    struct sym *s = lookup(yytext);
    s->count++;
}

.|\n   { }

%%

int main(void)
{
    yylex();

    for (int i = 0; i < NHASH; i++) {
        struct sym *sp = symtab[i];
        while (sp) {
            printf("%s: %d\n", sp->name, sp->count);
            sp = sp->next;
        }
    }

    return 0;
}
