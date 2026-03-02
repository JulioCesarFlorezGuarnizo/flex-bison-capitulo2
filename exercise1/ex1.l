%option noyywrap

%{
#include <stdio.h>
%}

%%

[^\n]*\n   {
                printf("LINEA COMPLETA: %s", yytext);
           }

[^\n]+     {
                printf("ULTIMA LINEA SIN \\n: %s\n", yytext);
           }

%%

int main(void)
{
    yylex();
    return 0;
}
