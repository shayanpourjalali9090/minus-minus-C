#include <stdio.h>
#include <stdlib.h>
#include <fcntl.h>
#include <unistd.h>
#include <stdarg.h>

int atoi(char* str){
    int x=0;
    for (int i=0;str[i]!=0;i++){
        x*=10;
        x+=str[i]-'0';
    }

}

void itoa(char* buf, int x){
    int i=0;
    bool is_neg=x<0;
    if (is_neg){
        buf[i++]='-';
        x=-x;
    }
    while (x){
        buf[i++]=x%10+'0';
        x/=10;
    }

    int p1=is_neg,p2=i-1;
    while (p1<p2){
        char tmp=buf[p1];
        buf[p1]=buf[p2];
        buf[p2]=tmp;
        p1++,p2--;
    }
    buf[i]='\0';
}

void myprintf(char* format, ...){
    va_list v;
    va_start(format);

    int i=0;

    

    va_end(v);
    
}

int main(int argc, char** argv){
    myprintf("hello %d\n", 12345);
    
    return 0;
}