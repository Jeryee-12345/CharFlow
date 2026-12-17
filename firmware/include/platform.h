#ifndef PLATFORM_H
#define PLATFORM_H
#include <stdint.h>
#define MMIO32(addr) (*(volatile uint32_t *)(uintptr_t)(addr))
#define UART_DATA MMIO32(0x40000000u)
#define UART_STATUS MMIO32(0x40000004u)
#define TEXT_INDEX MMIO32(0x40001000u)
#define TEXT_DATA MMIO32(0x40001004u)
#define TEXT_CURSOR_INDEX MMIO32(0x40001008u)
#define TEXT_CURSOR_CTRL MMIO32(0x4000100cu)
#endif
