package p; typedef enum logic [1:0] {I, R, W, D} st; typedef struct packed {logic v; logic [6:0] d;} pk; function automatic pk mk(logic [7:0] x); mk.v = ^x; mk.d = x[7:1] + 7'(x[0]); endfunction endpackage
module fsm import p::*;(input clk, rst_n, go, input [7:0] a, output pk o, output st s);
 st n; always_comb begin n = s; case (s) I: if (go) n = R; R: n = a[0] ? W : D; W: n = D; default: n = I; endcase end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= I; o <= '0; end else begin s <= n; if (s == R) o <= mk(a); end
endmodule
module w2 import p::*;(input clk, rst_n, input [3:0] go, input [7:0] a, output [7:0] o, output logic [7:0] sum);
 pk x [4]; st s [4]; for (genvar g=0;g<4;g++) fsm f(.clk, .rst_n, .go(go[g]), .a(a + 8'(g*3)), .o(x[g]), .s(s[g]));
 always_comb begin sum = 0; foreach (x[i]) if (x[i].v) sum += {1'b0, x[i].d}; end assign o = {s[3], s[2], s[1], s[0]};
endmodule
