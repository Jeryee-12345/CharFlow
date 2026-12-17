#include "terminal.h"
#include <assert.h>
#include <stdio.h>
static unsigned x,y,updates;
void terminal_write_cell(unsigned i,uint8_t c) { assert(i<2400); (void)c; }
void terminal_update_cursor(unsigned col,unsigned row) { assert(col<80 && row<30); x=col; y=row; ++updates; }
static void feed(const char *s) { while(*s) terminal_feed((uint8_t)*s++); }
int main(void) {
 terminal_init(); assert(x==0 && y==0 && updates==1);
 terminal_put('A'); assert(x==1 && y==0);
 terminal_put('\r'); assert(x==0 && y==0);
 terminal_put('\n'); assert(x==0 && y==1);
 feed("\033[5;10H"); assert(x==9 && y==4);
 unsigned old=updates; feed("\033[31;81H"); assert(x==9 && y==4 && updates==old);
 terminal_put('Z'); assert(x==10 && y==4);
 terminal_put(8); assert(x==9 && y==4);
 assert(terminal_set_cursor(79,4)); terminal_put('X'); assert(x==0 && y==5);
 terminal_put(127); assert(x==79 && y==4);
 assert(terminal_set_cursor(0,29)); terminal_put('\n'); assert(x==0 && y==29);
 assert(terminal_set_cursor(0,0)); old=updates; terminal_put(8); assert(x==0 && y==0 && updates==old);
 puts("PASS: cursor publication after input, ANSI positioning, wrap, CR/LF, deletion and scroll");
 return 0;
}
