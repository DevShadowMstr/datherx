/* Punto de entrada. Limine nos entrega la CPU en modo largo (x86_64),
 * con paging ya activo y el kernel cargado en la mitad alta.
 * Solo hay que montar una pila propia y saltar a C. */

.section .text
.global _start
.type _start, @function
_start:
    cli
    lea     stack_top(%rip), %rsp
    xor     %rbp, %rbp
    call    kmain

1:  cli
    hlt
    jmp     1b
.size _start, . - _start

.section .bss
.align 16
stack_bottom:
    .skip 16384
stack_top:

.section .note.GNU-stack,"",@progbits
