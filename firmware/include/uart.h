#ifndef UART_H
#define UART_H
#include <stdint.h>
int uart_get(uint8_t *value);
int uart_overflowed(void);
void uart_clear_overflow(void);
#endif
