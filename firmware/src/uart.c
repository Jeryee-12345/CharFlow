#include "platform.h"
#include "uart.h"
int uart_get(uint8_t *value) {
 if (!(UART_STATUS & 1u)) return 0;
 *value = (uint8_t)UART_DATA;
 return 1;
}
int uart_overflowed(void) { return (UART_STATUS & 4u) != 0; }
void uart_clear_overflow(void) { UART_STATUS = 4u; }
