#include "terminal.h"
#include <assert.h>
#include <stdio.h>
#include <string.h>
static uint8_t screen[2400];
static unsigned x,y,updates;
void terminal_write_cell(unsigned i,uint8_t c) { assert(i<2400); screen[i]=c; }
void terminal_update_cursor(unsigned col,unsigned row) { assert(col<80 && row<30); x=col; y=row; ++updates; }
static void feed(const char *s) { while(*s) terminal_feed((uint8_t)*s++); }
static void position(unsigned col,unsigned row) { assert(x==col && y==row); }
static void text(unsigned col,unsigned row,const char *s) {
 for(unsigned i=0;s[i];++i) assert(screen[row*80+col+i]==(uint8_t)s[i]);
}
int main(void) {
 terminal_init(); feed("ABC\r\n\b"); position(3,0); text(0,0,"ABC");
 terminal_put(8); position(2,0); text(0,0,"AB ");
 terminal_init(); feed("A\r\n\r\n\177"); position(0,1);
 terminal_put(127); position(1,0); text(0,0,"A");
 terminal_put(127); position(0,0); text(0,0," ");
 terminal_init(); feed("AB   \r\n\b"); position(2,0); text(0,0,"AB");
 terminal_put('X'); text(0,0,"ABX");
 terminal_init(); for(unsigned i=0;i<80;++i) terminal_put('A');
 position(0,1); terminal_put(8); position(79,0); assert(screen[78]=='A' && screen[79]==' ');
 puts("PASS: cross-line Backspace/DEL use actual row end, blank/trailing-space/full-row boundaries");


 /* Pos clearing must preserve every preceding cell, clear the destination,
  * keep the cursor fixed, and update the mirror used by later scrolling. */
 terminal_init();
 for(unsigned r=0;r<30;++r) {
  terminal_set_cursor(0,r);
  for(unsigned c=0;c<79;++c) terminal_put('K');
 }
 terminal_set_cursor(0,0); feed("Pos\r\n(6,7)");
 assert(screen[6*80+5]=='K'); /* No clear before confirmation. */
 uint8_t saved[485]; memcpy(saved,screen,sizeof saved);
 feed("\r\n"); position(5,6);
 assert(memcmp(saved,screen,sizeof saved)==0);
 for(unsigned i=485;i<2400;++i) assert(screen[i]==' ');
 feed("X"); text(5,6,"X "); position(6,6);
 terminal_set_cursor(0,29); terminal_put('\n');
 assert(screen[5*80+5]=='X');
 for(unsigned i=6*80;i<2400;++i) assert(screen[i]==' ');
 puts("PASS: Pos clears inclusive destination to screen end, preserves prefix/cursor and scroll mirror");
 terminal_init(); terminal_set_cursor(78,29); terminal_put('L');
 terminal_set_cursor(0,0); feed("Pos\r(80,30)\r"); position(79,29);
 assert(screen[2398]=='L' && screen[2399]==' ');
 terminal_set_cursor(0,0); feed("Pos\r(1,1)\r"); position(0,0);
 for(unsigned i=0;i<2400;++i) assert(screen[i]==' ');
 terminal_init(); terminal_set_cursor(0,29); feed("TAIL"); terminal_set_cursor(0,0);
 feed("Pos\r(81,1)\r"); text(0,29,"TAIL");
 terminal_init(); feed("ABC\033[1;1H"); text(0,0,"ABC");
 puts("PASS: Pos first/last cell bounds, invalid commit does not clear and ANSI stays move-only");

 terminal_init(); feed("Pos\r\n");
 text(0,0,"Pos"); text(0,1,"Please enter coordinates (x,y): ");
 unsigned prompt_x=x;
 feed("(10,4)\b\1775)"); text(prompt_x,1,"(10,5)");
 position(prompt_x+6,1); /* ')' must not submit. */
 feed("\r\nHello"); position(14,4); text(9,4,"Hello");
 puts("PASS: Pos prompt, visible BS/DEL editing, deferred Enter commit and CRLF consumed once");

 terminal_init(); feed("Pox\bs\n( 12 , 6 )\n"); position(11,5);
 terminal_init(); feed("pos\r(80,30)\r"); position(79,29);
 terminal_init(); feed("POS\r\n(81,1)\r\n");
 text(0,2,"Invalid coordinates."); text(0,3,"Please enter coordinates (x,y): ");
 feed("(1,31)\r(0,1)\r(1,0)\r(999,999)\r(12,\r\r");
 feed("(4,3)\r\nZ"); position(4,2); text(3,2,"Z");
 puts("PASS: command editing/case, LF/CR/CRLF, spaces, limits and invalid/incomplete/empty retry");

 terminal_init(); feed("Pos\r"); prompt_x=x;
 feed("\b\177"); position(prompt_x,1); text(0,1,"Please enter coordinates (x,y): ");
 for(unsigned i=0;i<80;++i) terminal_feed('A');
 position(prompt_x+32,1); feed("\r(2,2)\r"); position(1,1);
 puts("PASS: coordinate buffer bound and prompt protected from backspace");

 terminal_init(); terminal_set_cursor(39,4); feed("Z");
 terminal_set_cursor(0,5); feed("\b"); position(40,4); text(39,4,"Z");
 terminal_put(8); position(39,4); text(39,4," ");
 terminal_init(); terminal_set_cursor(0,29); feed("BOTTOM\r\n\b");
 position(6,28); text(0,28,"BOTTOM");
 const char *literal="plain (text) (4) (10,5)";
 terminal_init(); feed(literal); text(0,0,literal); position((unsigned)strlen(literal),0);
 terminal_init(); feed("XPos\r\n(3,2)"); text(0,1,"(3,2)"); position(5,1);
 terminal_init(); feed("\033[2;3HZ"); position(3,1); text(2,1,"Z");
 puts("PASS: sparse/scroll-aware Backspace, literal tuples outside Pos, exact command and ANSI compatibility");
 return 0;
}
