/* Gate 1 del proyecto: el kernel arranca bajo Limine y escribe en el
 * puerto serial COM1 (0x3F8). Sin libc: solo stdint y asm inline. */

#include <stdint.h>
#include <stddef.h>
#include "limine.h"

/* --- Marcadores del protocolo Limine ------------------------------- */

__attribute__((used, section(".limine_requests_start")))
static volatile uint64_t limine_requests_start_marker[] = LIMINE_REQUESTS_START_MARKER;

__attribute__((used, section(".limine_requests")))
static volatile uint64_t limine_base_revision[] = LIMINE_BASE_REVISION(3);

__attribute__((used, section(".limine_requests_end")))
static volatile uint64_t limine_requests_end_marker[] = LIMINE_REQUESTS_END_MARKER;

/* --- Puerto serial ------------------------------------------------- */

#define COM1 0x3F8

static inline void outb(uint16_t port, uint8_t value) {
    __asm__ volatile ("outb %0, %1" : : "a"(value), "Nd"(port));
}

static inline uint8_t inb(uint16_t port) {
    uint8_t value;
    __asm__ volatile ("inb %1, %0" : "=a"(value) : "Nd"(port));
    return value;
}

static void serial_init(void) {
    outb(COM1 + 1, 0x00); /* desactiva interrupciones */
    outb(COM1 + 3, 0x80); /* DLAB on */
    outb(COM1 + 0, 0x01); /* 115200 baudios */
    outb(COM1 + 1, 0x00);
    outb(COM1 + 3, 0x03); /* 8 bits, sin paridad, 1 stop */
    outb(COM1 + 2, 0xC7); /* FIFO on, clear, 14 bytes */
    outb(COM1 + 4, 0x0B); /* IRQs off, RTS/DSR set */
}

static void serial_putc(char c) {
    while ((inb(COM1 + 5) & 0x20) == 0) {
        /* espera a que el transmisor esté libre */
    }
    outb(COM1, (uint8_t)c);
}

static void serial_print(const char *s) {
    while (*s) {
        if (*s == '\n') serial_putc('\r');
        serial_putc(*s++);
    }
}

static void serial_hex(uint64_t v) {
    static const char digits[] = "0123456789abcdef";
    serial_print("0x");
    for (int i = 60; i >= 0; i -= 4)
        serial_putc(digits[(v >> i) & 0xF]);
}

/* --- Entrada ------------------------------------------------------- */

void kmain(void) {
    serial_init();

    serial_print("\n");
    serial_print("[os-propio] kernel vivo\n");

    if (LIMINE_BASE_REVISION_SUPPORTED(limine_base_revision)) {
        serial_print("[os-propio] protocolo Limine base revision 3: OK\n");
    } else {
        serial_print("[os-propio] ERROR: revision de Limine no soportada\n");
    }

    serial_print("[os-propio] kernel en ");
    serial_hex((uint64_t)(uintptr_t)&kmain);
    serial_print("\n");

    serial_print("[os-propio] gate 1 cumplido: hay salida por COM1\n");
}
