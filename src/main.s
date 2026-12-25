.include "utils.s"

.equ O_RDONLY, 0
.equ EOF, -1

.globl _start

.data
str1: .asciz "Incorrect number of args!"
str3: .asciz "Unexpected EOF"
str4: .asciz "Unclosed \""
str5: .asciz "flag"
str6: .asciz "type="
str7: .asciz "val="
str8: .asciz ""
token_list_capacity: .quad 128
token_list: .quad NULL
token_list_index: .quad 0
token_list_size: .quad 0
ast_capacity: .quad 128
ast_index: .quad 0
ast: .quad NULL

.bss

.text

_start:
	movq %rsp, %rbp

	leaq 8(%rsp), %rax
	movq (%rsp), %rbx
	pushq %rax
	pushq %rbx

	call main
	addq $16, %rsp

	pushq %rax
	call _exit

append_ast_node:
        #ARGS: rbp+16=@node

        pushq %rbp
        movq %rsp, %rbp

        cmpq $NULL, ast(%rip)
        jne 1f

        movq ast_node_capacity(%rip), %rax
        imulq $8, %rax
        pushq %rax
        call alloc
        addq $8, %rsp
        movq %rax, ast(%rip)

        1:

        movq ast_index(%rip), %rax
        cmpq %rax, ast_capacity(%rip)
        jne 2f

        movq ast_capacity(%rip), %rax
        pushq %rax
        imulq $8, %rax
        popq %rbx
        pushq %rax
        pushq %rbx
        pushq ast(%rip)
        call realloc
        addq $24, %rsp
        movq %rax, ast(%rip)

        2:
	
	movq ast_index(%rip), %rax
        movq ast(%rip), %rbx
        movq 16(%rbp), %rcx
        movq %rcx, (%rbx, %rax, 8)

        leave
        ret	

append_token:
	#ARGS: rbp+16=@token
	
	pushq %rbp
	movq %rsp, %rbp
	
	cmpq $NULL, token_list(%rip)
	jne 1f

	movq token_list_capacity(%rip), %rax
	imulq $8, %rax
	pushq %rax
	call alloc
	addq $8, %rsp
	movq %rax, token_list(%rip)

	1:

	movq token_list_index(%rip), %rax
	cmpq token_list_capacity(%rip), %rax
	jne 2f

	movq token_list_capacity(%rip), %rax
	imulq $8, %rax
	pushq %rax
	imulq $2, %rax
	movq %rax, token_list_capacity(%rip)
	popq %rbx
	pushq %rax
	pushq %rbx
	pushq token_list(%rip)
	call realloc
	addq $24, %rsp
	movq %rax, token_list(%rip)

	2:

	movq 16(%rbp), %rax
	movq token_list(%rip), %rbx
	movq token_list_index(%rip), %rcx
	imulq $8, %rcx
	movq %rax, (%rbx, %rcx)
	
	incq token_list_index(%rip)

	leave
	ret

lex:
	#ARGS: rbp+16=fd
	#VARS: rbp-8=c, rbp-1040=buf, rbp-1048=buf_i, rbp-1056=delim_token

	pushq %rbp
	movq %rsp, %rbp
	subq $1056, %rsp

	1:

	pushq 16(%rbp)
	call getc
	addq $8, %rsp
	cmpq $EOF, %rax
	je 2f
	cmpb $0, %al
	je 2f

	movq %rax, -8(%rbp)

	pushq -8(%rbp)
	call is_delimiter
	addq $8, %rsp

	cmpq $1, %rax
	je 3f

	leaq -1040(%rbp), %rax
	movq -8(%rbp), %rbx
	movq -1048(%rbp), %rcx
	movb %bl, (%rax, %rcx)
	incq -1048(%rbp)

	jmp 1b
	
	3:

	cmpq $0, -1048(%rbp)
	je 5f

	movq -1048(%rbp), %rax
	leaq -1040(%rbp), %rbx
	movb $0, (%rbx, %rax)

	leaq -1040(%rbp), %rax
	pushq %rax
	call strdup
	addq $8, %rsp

	pushq %rax
	call emit_token
	addq $8, %rsp

	pushq %rax
	call append_token
	addq $8, %rsp

	movq $0, -1048(%rbp)

	5:

	cmpb $' ', -8(%rbp)
	jne 6f

	jmp 4f

	6:

	cmpb $'\n', -8(%rbp)
	jne 7f

	jmp 4f

	7:

	cmpb $'\t', -8(%rbp)
	jne 8f

	jmp 4f

	8:

	cmpb $'+', -8(%rbp)
	jne 9f

	leaq operator1(%rip), %rax
	movq $OPERATOR, %rbx

	jmp 10f

	9:

	cmpb $'-', -8(%rbp)
	jne 11f

	leaq operator2(%rip), %rax
	movq $OPERATOR, %rbx

	jmp 10f

	11:

	cmpb $'*', -8(%rbp)
	jne 12f

	leaq operator3(%rip), %rax
	movq $OPERATOR, %rbx

	jmp 10f

	12:

	cmpb $'/', -8(%rbp)
	jne 13f

	pushq 16(%rbp)
	call getc
	addq $8, %rsp
	cmpq $EOF, %rax
	je 22f

	cmpb $'/', %al
	jne 34f

	35:

	pushq 16(%rbp)
	call getc
	addq $8, %rsp
	cmpq $EOF, %rax
	je 2f
	cmpb $'\n', %al
	je 4f

	jmp 35b

	34:

	pushq $-1
	pushq 16(%rbp)
	call lseek
	addq $16, %rsp

	leaq operator4(%rip), %rax
	movq $OPERATOR, %rbx

	jmp 10f

	13:

	cmpb $'%', -8(%rbp)
	jne 14f

	leaq operator5(%rip), %rax
	movq $OPERATOR, %rbx

	jmp 10f

	14:

	cmpb $'&', -8(%rbp)
	jne 17f

	pushq 16(%rbp)
	call getc
	addq $8, %rsp
	cmpq $EOF, %rax
	je 22f

	15:

	cmpb $'&', %al
	je 16f

	pushq $-1
	pushq 16(%rbp)
	call lseek
	addq $16, %rsp

	leaq operator6(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	16:

	leaq operator19(%rip), %rax
	movq $OPERATOR, %rbx

	jmp 10f

	17:

	cmpb $'^', -8(%rbp)
	jne 18f

	leaq operator7(%rip), %rax
	movq $OPERATOR, %rbx

	jmp 10f

	18:

	cmpb $'!', -8(%rbp)
	jne 19f

	pushq 16(%rbp)
	call getc
	addq $8, %rsp
	cmpq $EOF, %rax
	je 22f
	cmpb $'=', %al
	jne 30f

	leaq operator15(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	30:

	pushq $-1
	pushq 16(%rbp)
	call lseek
	addq $16, %rsp

	leaq operator8(%rip), %rax
	movq $OPERATOR, %rbx

	jmp 10f

	19:

	cmpb $'~', -8(%rbp)
	jne 20f

	leaq operator9(%rip), %rax
	movq $OPERATOR, %rbx

	jmp 10f

	20:

	cmpb $'>', -8(%rbp)
	jne 21f

	pushq 16(%rbp)
	call getc
	add $8, %rsp
	cmpq $EOF, %rax
	je 22f

	cmpb $'>', %al
	jne 23f

	leaq operator20(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	23:

	cmpb $'=', %al
	jne 24f

	leaq operator12(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	24:

	pushq $-1
	pushq 16(%rbp)
	call lseek
	addq $16, %rsp

	leaq operator10(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	21:

	cmpb $'<', -8(%rbp)
	jne 25f

	pushq 16(%rbp)
	call getc
	addq $8, %rsp
	cmpq $EOF, %rax
	je 22f
	cmpb $'<', %al
	jne 26f

	leaq operator21(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	26:

	cmpb $'=', %al
	jne 27f

	leaq operator13(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	27:

	pushq $-1
	pushq 16(%rbp)
	call lseek
	addq $16, %rsp

	leaq operator11(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	25:

	cmpb $'=', -8(%rbp)
	jne 28f

	pushq 16(%rbp)
	call getc
	addq $8, %rsp
	cmpq $EOF, %rax
	je 22f
	cmpb $'=', %al
	jne 29f

	leaq operator16(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	29:

	pushq $-1
	pushq 16(%rbp)
	call lseek
	addq $16, %rsp

	leaq operator14(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	28:

	cmpb $'|', -8(%rbp)
	jne 30f

	pushq 16(%rbp)
	call getc
	addq $8, %rsp
	cmpq $EOF, %rax
	je 22f

	cmpb $'|', %al
	jne 31f

	leaq operator18(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	31:

	pushq $-1
	pushq 16(%rbp)
	call lseek
	addq $16, %rsp

	leaq operator17(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	30:

	cmpb $'$', -8(%rbp)
	jne 31f

	leaq operator22(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	31:

	cmpb $'@', -8(%rbp)
	jne 32f

	leaq operator23(%rip), %rax
	movq $OPERATOR, %rbx
	jmp 10f

	32:

	cmpb $'"', -8(%rbp)
	jne 36f

	37:

	pushq 16(%rbp)
	call getc
	addq $8, %rsp

	cmpq $EOF, %rax
	je 39f

	cmpb $'"', %al
	je 38f

	leaq -1040(%rbp), %rbx
	movq -1048(%rbp), %rcx
	movb %al, (%rbx, %rcx)

	incq -1048(%rbp)
	jmp 37b

	38:

	leaq -1040(%rbp), %rax
	movq -1048(%rbp), %rbx
	movb $0, (%rax, %rbx)

	movq $0, -1048(%rbp)

	pushq %rax
	call strdup
	addq $8, %rsp

	movq $STRING, %rbx
	jmp 10f

	36:

	pushq $2
	call alloc
	addq $8, %rsp

	movb -8(%rbp), %bl
	movb %bl, 0(%rax)
	movb $0, 1(%rax)

	movq $DELIMITER, %rbx

	jmp 10f

	39:

	leaq str4(%rip), %rax
	pushq %rax
	call _err

	22:

	leaq str3(%rip), %rax
	pushq %rax
	call _err

	10:

	pushq %rax
	pushq %rbx
	call create_token
	addq $16, %rsp
	pushq %rax
	call append_token
	addq $8, %rsp

	jmp 4f

	4:

	jmp 1b

	2:

	leave
	ret

print_tokens:
	#VARS: rbp-8=i, rbp-16=curtype, rbp-24=curval
	
	pushq %rbp
	movq %rsp, %rbp
	subq $24, %rsp
	
	movq $0, -8(%rbp)

	1:
	
	movq -8(%rbp), %rax
	cmpq %rax, token_list_index(%rip)
	je 2f

	movq token_list(%rip), %rbx
	movq (%rbx, %rax, 8), %rax
	movq TOKEN_TYPE(%rax), %rbx
	movq %rbx, -16(%rbp)
	movq TOKEN_VALUE(%rax), %rbx
	movq %rbx, -24(%rbp)

	leaq str6(%rip), %rax
	pushq %rax
	call print
	addq $8, %rsp

	pushq -16(%rbp)
	call putsd
	addq $8, %rsp

	leaq str7(%rip), %rax
	pushq %rax
	call print
	addq $8, %rsp

	pushq -24(%rbp)
	call puts
	addq $8, %rsp

	incq -8(%rbp)
	jmp 1b
	
	2:
	
	leave
	ret

peek:
	
	pushq %rbp
	movq %rsp, %rbp
	
	movq token_list_index(%rip), %rax
	cmpq %rax, token_list_size(%rip)
	jne 1f
	
	leaq str3(%rip), %rax
	pushq %rax
	call _err

	1:
	
	movq token_list(%rip), %rax
	movq token_list_index(%rip), %rbx
	movq (%rax, %rbx, 8), %rax
	
	leave
	ret

advance:
	
	pushq %rbp
	movq %rsp, %rbp
	
	call peek
	incq token_list_index(%rip)
	
	leave
	ret

parse_statement:
	#VARS: rbp-8=curtoken
	
	pushq %rbp
	movq %rsp, %rbp
	subq $8 , %rsp
	
		
	
	leave
	ret

parse:
	#VARS: rbp-8=
	
	pushq %rbp
	movq %rsp, %rbp
	subq $ ,%rsp

	movq token_list_index(%rip), %rax
	movq %rax, token_list_size(%rip)
	movq $0, token_list_index(%rip)

	1:

	movq token_list_index(%rip), %rax
	cmpq %rax, token_list_size(%rip)
	je 2f
	
	call parse_statement
	jmp 1b	

	2:	

	leave
	ret

main: 
	#ARGS: rbp+16=argc, rbp+24=argv
	#VARS: rbp-8=input_file, rbp-16=output_file, rbp-24=fd

	pushq %rbp
	movq %rsp, %rbp
	subq $16, %rsp

	movq $0, -8(%rbp)

	cmpq $3, 16(%rbp)
	je 1f
	leaq str1(%rip), %rax
	pushq %rax
	call _err

	1:

	movq 24(%rbp), %rax
	
	movq 8(%rax), %rbx
	movq %rbx, -8(%rbp)
	movq 16(%rax), %rbx
	movq %rbx, -16(%rbp)

	pushq $O_RDONLY
	pushq -8(%rbp)
	call open
	addq $16, %rsp
	movq %rax, -24(%rbp)

	pushq -24(%rbp)
	call lex
	addq $8, %rsp

	call parse

	xorq %rax, %rax

	leave
	ret
