#include <stdio.h>
#include <stdlib.h>

int main(int argc, char** argv){
    int cur=argc>1?atoi(argv[1]):1;

    while (true){
        printf("%d",cur);
        char tmp[32];
        getc(stdin);
        cur++;

    }

    return 0;
}