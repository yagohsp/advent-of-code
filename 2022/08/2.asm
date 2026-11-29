default rel

%include "../consts.asm"
%include "macros.asm"
%include "utils.asm"

PUZZLE_BUFFER_SIZE	equ	1024*1024

section .rodata
	filename	db	"demo.txt", NULL

section .bss
	cols			resq	1
	rows			resq	1

	puzzle			resb	PUZZLE_BUFFER_SIZE
	puzzle_len		resq	1

	left_map		resb	PUZZLE_BUFFER_SIZE
	right_map		resb	PUZZLE_BUFFER_SIZE
	top_map			resb	PUZZLE_BUFFER_SIZE
	bottom_map		resb	PUZZLE_BUFFER_SIZE

	best_tree	 	resq 	1

section .text
global _start
_start:
	sys_open filename, O_RDONLY
	mov rdi, rax
	sys_read rdi, puzzle, PUZZLE_BUFFER_SIZE

	; get cols count
	mov rdi, puzzle
	call str_len
	mov [cols], rax

	lea rdi, [puzzle]
	lea rsi, [puzzle]
	cld

.copy_line:
	mov rcx, rax

	cmp byte [rsi], 0
	je .get_puzzle_len

	rep movsb
	inc rsi
	inc qword [rows]
	jmp .copy_line

.get_puzzle_len:
	mov byte [rdi], 0

	; puzzle_len = rows * cols
	mov rax, [rows]
	imul rax, [cols]
	mov [puzzle_len], rax


	; map left to right and right to left maps
	mov rdi, puzzle
	mov rsi, left_map
	mov rdx, 1
	call write_horizontal_map

	mov rdi, puzzle
	add rdi, [puzzle_len]
	dec rdi
	mov rsi, right_map
	add rsi, [puzzle_len]
	dec rsi
	mov rdx, -1
	call write_horizontal_map

	; map top to bottom and bottom to top maps
	mov rdi, puzzle
	mov rsi, top_map
	mov rdx, 1
	call write_vertical_map

	mov rdi, puzzle
	add rdi, [puzzle_len]
	dec rdi
	mov rsi, bottom_map
	add rsi, [puzzle_len]
	dec rsi
	mov rdx, -1
	call write_vertical_map

	xor eax, eax
	xor edi, edi
	xor esi, esi

.get_tree_value:
	xor ebx, ebx

.look_up:
	call move_up
	cmp rax, TRUE
	je .look_down

	call get_value_at
	cmp rax, 

	inc rcx
	jmp .lool_up


.look_down:
	

.exit:
	mov rdi, 0
	sys_exit rdi

; in 	rdi = *puzzle start, rsi = *map start, rdx = iterator operand
write_horizontal_map:
	mov r8d, [rows]

.next_line:
	mov r9d, [cols]
	mov eax, '0'

.next_tree:
	mov byte [rsi], al

	movzx r11d, byte [rdi]
	cmp r11d, eax
	cmova eax, r11d

	add rdi, rdx
	add rsi, rdx

	dec r9
	jnz .next_tree

	dec r8
	jnz .next_line

	ret

; in 	rdi = *puzzle start, rsi = *map start, rdx = iterator operand
write_vertical_map:
	xor r8d, r8d	; cols counter

	mov r10, [rows]
	imul r10, rdx

.next_line:
	mov r9, [rows]
	mov eax, '0'

	mov rcx, r8
	imul rcx, rdx

.next_tree:
	mov byte [rsi + rcx], al

	movzx r11d, byte [rdi + rcx]
	cmp r11d, eax
	cmova eax, r11d

	add rcx, r10

	dec r9
	jnz .next_tree

	inc r8
	cmp r8, [rows]
	jb .next_line

	ret


; pega x e y
; pra direita
	; +x
	; soma 1
	; x é final? 
		; volta
	; valor de x <= arvore
		; volta
	; repete



; in	rdi = x, rsi = y
; out	rax = reached end boolean, rdi = x, rsi = y
get_next_position:
	inc rdi
	cmp rdi, [cols]
	je .next_row
	mov rax, FALSE
	ret

.next_row:
	mov rdi, 0
	inc rsi
	cmp rsi, [rows]
	je .is_end
	mov rax, FALSE
	ret

.is_end:
	mov rax, TRUE
	ret

; in	rdi = x, rsi = y
; out	rax = reached end boolean, rdi = x, rsi = y
move_right:
	mov r8, rdi

	inc rdi
	cmp rdi, [cols]
	je .is_end
	mov rax, FALSE
	ret

.is_end:
	mov rdi, r8
	mov rax, TRUE
	ret

; in	rdi = x, rsi = y
; out	rax = reached end boolean, rdi = x, rsi = y
move_left:
	mov r8, rdi

	dec rdi
	cmp rdi, 0
	js .is_end
	mov rax, FALSE
	ret

.is_end:
	mov rdi, r8
	mov rax, TRUE
	ret

; in	rdi = x, rsi = y
; out	rax = reached end boolean, rdi = x, rsi = y
move_down:
	mov r8, rsi

	inc rsi
	cmp rsi, [rows]
	je .is_end
	mov rax, FALSE
	ret

.is_end:
	mov rsi, r8
	mov rax, TRUE
	ret

; in	rdi = x, rsi = y
; out	rax = reached end boolean, rdi = x, rsi = y
move_up:
	mov r8, rsi

	dec rsi
	cmp rsi, 0
	js .is_end
	mov rax, FALSE
	ret

.is_end:
	mov rsi, r8
	mov rax, TRUE
	ret

; in	rdi = x, rsi = y
; out	rax = position value
