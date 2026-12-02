default rel

%include "../consts.asm"
%include "../macros.asm"
%include "utils.asm"

PUZZLE_BUFFER_SIZE	equ	1024*1024

section .rodata
	filename	db	"puzzle.txt", NULL

section .bss
	puzzle		resb	PUZZLE_BUFFER_SIZE
	nums_array	resb	1000
	top1		resq 	1
	top2		resq	1
	top3		resq	1
	buffer		resb	100

section .data
		
section .text
global _start
_start:
	sys_open filename, O_RDONLY
	mov rbx, rax					; file descriptor
	sys_read rbx, puzzle, PUZZLE_BUFFER_SIZE

	lea rbx, puzzle

.add_number:
	cmp byte [rbx], NULL
	je .order_lowest

	mov rdi, rbx
	call str_to_uint
	mov rbx, rdi		; move to next number

	lea rcx, [nums_array + rax]
	inc byte [rcx]

	inc rbx			; jump LF
	jmp .add_number

.order_lowest:
	mov ebx, 999

.check:
	mov rdi, rbx
	call check_for_top3

	dec rbx			; jump LF
	jns .check

.end:
	mov rdi, [top1]
	imul rdi, [top2]
	imul rdi, [top3]
	mov rsi, buffer
	call print_uint

	mov rdi, 0
	sys_exit rdi

; in	rdi = number
check_for_top3:
	movzx eax, byte [nums_array + rdi]
	cmp rax, 0
	je .ret

	cmp rdi, [top1]
	je .ret
	
	cmp [top1], 0
	jne .continue_1
	mov [top1], rdi
	ret

	.continue_1:
	movzx eax, byte [nums_array + rdi]
	mov rcx, [top1]
	cmp al, byte [nums_array + rcx]
	jae .try_top2

	xchg rdi, [top1]
	xchg rdi, [top2]
	cmp rdi, [top1]
	je .ret

	mov [top3], rdi
	ret

.try_top2:
	cmp rdi, [top2]
	je .ret
	
	cmp [top2], 0
	jne .continue_2
	mov [top2], rdi
	ret

	.continue_2:
	movzx eax, byte [nums_array + rdi]
	mov rcx, [top2]
	cmp al, byte [nums_array + rcx]
	jae .try_top3

	xchg rdi, [top2]
	mov [top3], rdi
	ret

.try_top3:
	cmp rdi, [top3]
	je .ret
	
	cmp [top3], 0
	jne .continue_3
	mov [top3], rdi
	ret

	.continue_3:
	movzx eax, byte [nums_array + rdi]
	mov rcx, [top3]
	cmp al, byte [nums_array + rcx]
	jae .ret

	mov [top3], rdi

.ret:
	ret
