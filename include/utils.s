.equ KEYWORD, 0
.equ IDENTIFIER, 1
.equ NUMBER, 2
.equ STRING, 3
.equ DELIMITER, 4
.equ OPERATOR, 5
.equ EXPRESSION, 6
.equ IF_STATEMENT, 7
.equ WHILE_STATEMENT, 8
.equ BREAK, 9
.equ CONTINUE, 10
.equ FUNCTION_DEFINITION, 11
.equ FUNCTION_CALL, 12

.equ NULL, 0
.equ TOKEN_SIZE, 8*2
.equ TOKEN_TYPE, 0
.equ TOKEN_VALUE, 8
.equ SEEK_CUR, 1
.equ AST_NODE_SIZE, 8*4
.equ AST_NODE_TYPE, 0
.equ AST_NODE_VALUE, 8
.equ AST_NODE_LEFT, 16
.equ AST_NODE_RIGHT, 24

.data
str2: .asciz "unexpected token"

arena_ptr: .quad 0

delimiters: .asciz " \n\t(){}!\"\'/$*&|!~@^%:;.,<>?[]-+="

delimiter1: .asciz ";"
delimiter2: .asciz "("
delimiter3: .asciz ")"
delimiter4: .asciz "{"
delimiter5: .asciz "}"
delimiter6: .asciz "["
delimiter7: .asciz "]"
delimiter8: .asciz ","
delimiter9: .asciz "\""

operator1: .asciz "+"
operator2: .asciz "-"
operator3: .asciz "*"
operator4: .asciz "/"
operator5: .asciz "%"
operator6: .asciz "&"
operator7: .asciz "^"
operator8: .asciz "!"
operator9: .asciz "~"
operator10: .asciz ">"
operator11: .asciz "<"
operator12: .asciz ">="
operator13: .asciz "<="
operator14: .asciz "="
operator15: .asciz "!="
operator16: .asciz "=="
operator17: .asciz "|"
operator18: .asciz "||"
operator19: .asciz "&&"
operator20: .asciz ">>"
operator21: .asciz "<<"
operator22: .asciz "$"
operator23: .asciz "@"

operators: .quad operator1, operator2, operator3, operator4, operator5, operator6, operator7, operator8, operator9, operator10, operator11, operator12, operator13, operator14, operator15, operator16, operator17, operator18, operator19, operator20, operator21, operator22, operator23, NULL

keyword1: .asciz "return"
keyword2: .asciz "break"
keyword3: .asciz "continue"
keyword4: .asciz "if"
keyword5: .asciz "else"
keyword6: .asciz "func"
keyword7: .asciz "while"
keyword8: .asciz "let"

keywords: .quad keyword1, keyword2, keyword3, keyword4, keyword5, keyword6, keyword7, keyword8, NULL

.bss

arena: .space 65536
tmpbuf: .space 32

.text

create_ast_node:
	#ARGS: rbp+16=type
	
	pushq %rbp
	movq %rsp, %rbp
	
	pushq $AST_NODE_SIZE
	call alloc
	addq $8, %rsp
	
	movq 16(%rbp), %rbx
	movq %rbx, AST_NODE_TYPE(%rax)
	
	leave
	ret

create_token:
    #ARGS: rbp+16=type, rbp+24=value
    
    pushq %rbp
    movq %rsp, %rbp
    
    pushq $TOKEN_SIZE
    call alloc
    addq $8, %rsp

    movq 16(%rbp), %rbx
    movq 24(%rbp), %rcx

    movq %rbx, TOKEN_TYPE(%rax)
    movq %rcx, TOKEN_VALUE(%rax)
    
    leave
    ret

emit_token:
    #ARGS: rbp+16=buf
    #VARS: rbp-8=token_type
    
    pushq %rbp
    movq %rsp, %rbp
    subq $8 ,%rsp
    
    pushq 16(%rbp)
    call is_keyword
    addq $8, %rsp
    cmpq $1, %rax
    jne 1f

    movq $KEYWORD, -8(%rbp)
    jmp 3f

    1:

    pushq 16(%rbp)
    call is_numeric
    addq $8, %rsp
    cmpq $1, %rax
    jne 2f

    movq $NUMBER, -8(%rbp)
    jmp 3f

    2:

    movq $IDENTIFIER, -8(%rbp)

    3:

    pushq 16(%rbp)
    pushq -8(%rbp)
    call create_token
    addq $16, %rsp

    leave
    ret

strdup:
    #ARGS: rbp+16=str
    #VARS: rbp-8=n, rbp-16=new

    pushq %rbp
    movq %rsp, %rbp
    subq $16, %rsp
    
    pushq 16(%rbp)
    call strlen
    addq $8, %rsp

    incq %rax
    movq %rax, -8(%rbp)
    pushq %rax
    call alloc
    addq $8, %rsp
    movq %rax, -16(%rbp)

    pushq -8(%rbp)
    pushq 16(%rbp)
    pushq -16(%rbp)
    call memcpy
    addq $24, %rsp

    movq -16(%rbp), %rax

    leave
    ret

is_keyword:
    #ARGS: rbp+16=str
    #VARS: rbp-8=i, rbp-16=res
    
    pushq %rbp
    movq %rsp, %rbp
    subq $16 ,%rsp
    
    movq $0, -8(%rbp)
    movq $0, -16(%rbp)

    1:
    
    movq -8(%rbp), %rax
    leaq keywords(%rip), %rbx
    cmpq $NULL, (%rbx, %rax, 8)
    je 2f

    pushq 16(%rbp)
    pushq (%rbx, %rax, 8)
    call strcmp
    addq $16, %rsp
    cmpq $0, %rax
    jne 3f

    movq $1, -16(%rbp)
    jmp 2f

    3:

    incq -8(%rbp)
    jmp 1b
    
    2:
    
    movq -16(%rbp), %rax

    leave
    ret

is_numeric:
    #ARGS: rbp+16=str
    #VARS: rbp-8=i, rbp-16=res
    
    pushq %rbp
    movq %rsp, %rbp
    subq $16 ,%rsp

    movq 16(%rbp), %rax
    movb (%rax), %al
    movzbq %al, %rax
    pushq %rax
    call is_digit
    addq $8, %rsp
    cmpq $0, %rax
    jne 1f
    movq $0, -16(%rbp)
    jmp 2f

    1:

    movq $1, -8(%rbp)
    movq $1, -16(%rbp)
    
    1:
    
    movq -8(%rbp), %rax
    movq 16(%rbp), %rbx
    cmpb $0, (%rbx, %rax)
    je 2f

    movb (%rbx, %rax), %al
    movzbq %al, %rax
    pushq %rax
    call is_digit
    addq $8, %rsp
    cmpq $1, %rax
    je 3f
    leaq str2(%rip), %rax
    pushq %rax
    call _err

    3:

    incq -8(%rbp)
    jmp 1b
    
    2:

    movq -16(%rbp), %rax
    
    leave
    ret

is_digit:
    #ARGS: rbp+16=c
    
    pushq %rbp
    movq %rsp, %rbp
    
    cmpb $'0', 16(%rbp)
    setge %al
    cmpb $'9', 16(%rbp)
    setle %bl
    and %al, %bl

    movzbq %bl, %rax
    
    leave
    ret

is_operator:
    #ARGS: rbp+16=str
    #VARS: rbp-8=i, rbp-16=res
    
    pushq %rbp
    movq %rsp, %rbp
    subq $8, %rsp
    
    movq $0, -8(%rbp)
    movq $0, -16(%rbp)

    1:
    
    movq -8(%rbp), %rax
    leaq operators(%rip), %rbx
    cmpq $NULL, (%rbx, %rax, 8)
    je 2f

    pushq (%rbx, %rax, 8)
    pushq 16(%rbp)
    call strcmp
    addq $16, %rsp
    cmpq $0, %rax
    jne 3f
    movq $1, -16(%rbp)
    jmp 2f

    3:

    incq -8(%rbp)
    jmp 1b
    
    2:

    movq -16(%rbp), %rax
    
    leave
    ret

is_delimiter:
    #ARGS: rbp+16=c
    
    pushq %rbp
    movq %rsp, %rbp
    
    xorq %rax, %rax
    xorq %rdx, %rdx
    leaq delimiters(%rip), %rbx
    movq 16(%rbp), %rcx

    1:
    
    cmpb $0, (%rbx, %rax)
    je 2f

    cmpb %cl, (%rbx, %rax)
    jne 3f
    movq $1, %rdx
    jmp 2f

    3:

    incq %rax
    jmp 1b
    
    2:
    
    movq %rdx, %rax

    leave
    ret
    
alloc:
    #ARGS: rbp+16=size

    pushq %rbp
    movq %rsp, %rbp

    movq arena_ptr(%rip), %rax
    leaq arena(%rip), %rbx
    addq %rbx, %rax
    pushq %rax

    movq 16(%rbp), %rbx
    addq %rbx, arena_ptr(%rip)

    popq %rax

    leave
    ret

realloc:
    #ARGS: rbp+16=ptr, rbp+24=old_size, rbp+32=new_size
    #VARS: rbp-8=new
    
    pushq %rbp
    movq %rsp, %rbp
    subq $8, %rsp
    
    pushq 32(%rbp)
    call alloc
    addq $8, %rsp
    movq %rax, -8(%rbp)

    pushq 24(%rbp)
    pushq 16(%rbp)
    pushq %rax
    call memcpy
    addq $24, %rsp
    
    movq -8(%rbp), %rax

    leave
    ret

memcpy:
    #ARGS: rbp+16=dest, rbp+24=src, rbp+32=n
    
    pushq %rbp
    movq %rsp, %rbp
    
    cld

    movq 16(%rbp), %rdi
    movq 24(%rbp), %rsi
    movq 32(%rbp), %rcx
    rep movsb
    
    leave
    ret

strlen:
    #ARGS: rbp+16=str

    pushq %rbp
    movq %rsp, %rbp

    movq $0, %rax
    movq 16(%rbp), %rbx

    1:

    cmpb $0, (%rbx, %rax)
    je 2f
    incq %rax
    jmp 1b

    2:

    leave
    ret

putchar:
    #ARGS: rbp+16=char

    pushq %rbp
    movq %rsp, %rbp

    movq $1, %rax
    movq $1, %rdi
    leaq 16(%rbp), %rsi
    movq $1, %rdx
    syscall

    leave
    ret

putsc:
    #ARGS: rbp+16=c
    
    pushq %rbp
    movq %rsp, %rbp
    
    leaq tmpbuf(%rip), %rax
    movb 16(%rbp), %al
    movb %al, 0(%rax)
    movb $0, 1(%rax)
    pushq %rax
    call puts
    addq $8, %rsp
    
    leave
    ret

putsd:
    #ARGS: rbp+16=int
    
    pushq %rbp
    movq %rsp, %rbp
    
    pushq 16(%rbp)
    leaq tmpbuf(%rip), %rax
    pushq %rax
    call itoa
    addq $16, %rsp

    leaq tmpbuf(%rip), %rax
    pushq %rax
    call puts
    addq $8, %rsp
    
    leave
    ret

print:
    #ARGS: rbp+16=str
    
    pushq %rbp
    movq %rsp, %rbp

    pushq 16(%rbp)
    call strlen
    addq $8, %rsp

    pushq %rax
    pushq 16(%rbp)
    pushq $1
    call write
    addq $24, %rsp
    
    leave
    ret

puts:
    #ARGS: rbp+16=str

    pushq %rbp
    mov %rsp, %rbp

    pushq 16(%rbp)
    call strlen
    addq $8, %rsp

    pushq %rax
    movq $1, %rax
    movq $1, %rdi
    movq 16(%rbp), %rsi
    popq %rdx
    syscall

    pushq $'\n'
    call putchar
    addq $8, %rsp

    leave
    ret

strcmp:
    #ARGS: rbp+16=s1, rbp+24=s2
    
    pushq %rbp
    movq %rsp, %rbp
    
    movq $0, %rax
    movq 16(%rbp), %rbx
    movq 24(%rbp), %rcx

    1:
    
    cmpb $0, (%rbx, %rax)
    je 2f
    cmpb $0, (%rcx, %rax)
    je 2f

    movb (%rbx, %rax), %dl
    cmpb %dl, (%rcx, %rax)
    jne 2f

    incq %rax
    jmp 1b
    
    2:

    movb (%rcx, %rax), %dl
    cmpb %dl, (%rbx, %rax)
    jge 1f
    movq $-1, %rax
    jmp 2f

    1:

    je 3f
    movq $1, %rax
    jmp 2f


    3:

    movq $0, %rax

    2:
    
    leave
    ret

itoa:
    #ARGS: rbp+16=buf, rbp+24=x
    #VARS: rbp-8=size, rbp-16=p1, rbp-24=p2, rbp-32=is_neg

    pushq %rbp
    movq %rsp, %rbp
    subq $32, %rsp

    movq $0, -8(%rbp)

    cmpq $0, 24(%rbp)
    jne 1f

    movq 16(%rbp), %rax
    movb $'0', 0(%rax)
    movb $0, 1(%rax)

    leave
    ret

    1:

    setl %al
    movzbq %al, %rax
    movq %rax, -32(%rbp)
    addq %rax, -8(%rbp)
    movq %rax, -16(%rbp)

    cmpq $1, %rax
    jne 1f
    movq 16(%rbp), %rax
    movb $'-', (%rax)
    negq 24(%rbp)

    1:

    cmpq $0, 24(%rbp)
    je 2f

    movq 24(%rbp), %rax
    movq $10, %rbx
    cqto
    idivq %rbx
    movq %rdx, %rax
    addq $'0', %rax
    movq %rax, %rcx

    movq -8(%rbp), %rax
    movq 16(%rbp), %rbx
    movb %cl, (%rax, %rbx)
    incq -8(%rbp)

    movq 24(%rbp), %rax
    movq $10, %rbx
    cqto
    idiv %rbx
    movq %rax, 24(%rbp)

    jmp 1b

    2:
    
    movq 16(%rbp), %rax
    movq -8(%rbp), %rbx
    movb $0, (%rax, %rbx)

    movq -8(%rbp), %rax
    subq $1, %rax
    movq %rax, -24(%rbp)

    1:

    movq -16(%rbp), %rax
    cmpq -24(%rbp), %rax
    jge 2f

    movq -24(%rbp), %rbx
    movq 16(%rbp), %rcx
    movb (%rcx, %rax), %dl
    movb (%rcx, %rbx), %dil
    movb %dil, (%rcx, %rax)
    movb %dl, (%rcx, %rbx)

    incq -16(%rbp)
    decq -24(%rbp)

    jmp 1b

    2:

    leave
    ret

getc:
    #ARGS: rbp+16=fd
    #VARS: rbp-8=c

    pushq %rbp
    movq %rsp, %rbp
    subq $8, %rsp

    movq $0, -8(%rbp)

    pushq $1
    leaq -8(%rbp), %rax
    pushq %rax
    pushq 16(%rbp)
    call read
    addq $24, %rsp

    cmpq $EOF, %rax
    je 1f

    movb -8(%rbp), %al
    movzbq %al, %rax

    1:

    leave
    ret

read:
    #ARGS: rbp+16=fd, rbp+24=buf, rbp+32=count

    pushq %rbp
    movq %rsp, %rbp

    movq $0, %rax
    movq 16(%rbp), %rdi
    movq 24(%rbp), %rsi
    movq 32(%rbp), %rdx
    syscall

    leave
    ret

write:
    #ARGS: rbp+16=fd, rbp+24=buf, rbp+32=n

    pushq %rbp
    movq %rsp, %rbp

    movq $1, %rax
    movq 16(%rbp), %rdi
    movq 24(%rbp), %rsi
    movq 32(%rbp), %rdx
    syscall

    leave
    ret

open:
    #ARGS: rbp+16=path, rbp+24=flags
    
    pushq %rbp
    movq %rsp, %rbp
    
    movq $2, %rax
    movq 16(%rbp), %rdi
    movq 24(%rbp), %rsi
    movq $0644, %rdx
    syscall

    leave
    ret

abs:
    #ARGS: rbp+16=a

    pushq %rbp
    movq %rsp, %rbp

    #return a<0?-a:a;
    movq 16(%rbp), %rax
    cmpq $0, %rax
    jge 1f
    negq %rax

    1:

    leave
    ret

atoi:
    #ARGS: rbp+16=str
    #VARS: rbp-8=x, rbp-16=i, rbp-24=is_neg

    pushq %rbp
    movq %rsp, %rbp
    subq $24, %rsp

    movq $0, -8(%rbp)
    movq $0, -16(%rbp)

    movq 16(%rbp), %rax
    cmpb $'-', (%rax)
    sete %al
    movzbq %al, %rax
    movq %rax, -24(%rbp)
    addq %rax, -16(%rbp)

    1:

    movq 16(%rbp), %rax
    movq -16(%rbp), %rbx
    cmpb $0, (%rax, %rbx)
    je 2f

    movq -8(%rbp), %rax
    imulq $10, %rax
    movq %rax, -8(%rbp)

    movq -16(%rbp), %rax
    movq 16(%rbp), %rbx
    movb (%rbx, %rax), %al
    subb $'0', %al
    movzbq %al, %rax
    addq %rax, -8(%rbp)

    incq -16(%rbp)

    jmp 1b

    2:

    movq -8(%rbp), %rax
    cmpq $1, -24(%rbp)
    jne 1f
    negq %rax

    1:

    leave
    ret

lseek:
    #ARGS: rbp+16=fd, rbp+24=offset
    
    pushq %rbp
    movq %rsp, %rbp
    
    movq $8, %rax
    movq 16(%rbp), %rdi
    movq 24(%rbp), %rsi
    movq $SEEK_CUR, %rdx
    syscall
    
    leave
    ret

_err:
    #ARGS: rbp+16=msg

    pushq %rbp
    movq %rsp, %rbp

    pushq 16(%rbp)
    call puts
    addq $8, %rsp

    pushq $1
    call _exit

    leave
    ret

_exit:
    #ARGS: rbp+16=status

    pushq %rbp
    movq %rsp, %rbp

    movq $60, %rax
    movq 16(%rbp), %rdi
    syscall

    leave
    ret
