#include <stdio.h>
#include <string.h>
#include <stdlib.h>

int rows,cols;
char* table[17][4]={
    {"64", "32", "16", "8"},
    {"RAX", "EAX", "AX", "AH/AL"},
    {"RBX", "EBX", "BX", "BH/BL"},
    {"RCX", "ECX", "CX", "CH/CL"},
    {"RDX", "EDX", "DX", "DH/DL"},
    {"RDI", "EDX", "DI", "DIL"},
    {"RSI", "ESX", "SI", "SIL"},
    {"RBP", "EBP", "BP", "BPL"},
    {"RSP", "ESP", "SP", "SPL"},
    {"R8", "R8D", "R8W", "R8B"},
    {"R9", "R9D", "R9W", "R9B"},
    {"R10", "R10D", "R10W", "R10B"},
    {"R11", "R11D", "R11W", "R11B"},
    {"R12", "R12D", "R12W", "R12B"},
    {"R13", "R13D", "R13W", "R13B"},
    {"R14", "R14D", "R14W", "R14B"},
    {"R15", "R15D", "R15W", "R15B"},
};

void print_row(int rowi){
    char** row=table[rowi];

    for (int i=0;i<cols;i++){
        printf("%s%s",row[i],i<cols-1?"\t":"");
    }

    printf("\n");
    if (!rowi)printf("\n");
}

void err(char* msg){
    fprintf(stderr,msg);
    exit(1);
}

void toupperstr(char* str){
    for (int i=0;str[i]!=0;i++){
        if (str[i]>='a' && str[i]<='z')str[i]-=32;
    }
}

int main(int argc, char** argv){
    rows=sizeof(table)/(sizeof(table[0]));
    cols=sizeof(table[0])/sizeof(char*);

    if (argc==1){
        for (int i=0;i<rows;i++){
            print_row(i);
        }

    }
    else{
        print_row(0);
        for (int i=1;i<argc;i++){
            char* arg=argv[i];
            
            int row;
            for (row=1;row<rows;row++){
                bool found=false;
                for (int col=0;col<cols;col++){
                    toupperstr(arg);
                    if (strcmp(table[row][col],arg)==0){
                        found=true;
                        break;
                    }
                }
                if (found)break;
            }
            if (row==rows){
                char* buf=malloc(strlen(arg)+32);
                sprintf(buf,"Unexpected arg: %s\n",arg);
                err(buf);

            }

            print_row(row);
            
        }

    }

    return 0;
}