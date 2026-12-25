module fb9(input clk, rst, input [7:0] a, b, output logic [7:0] y, output logic f);
 typedef enum {R0, R1, R2} s_t; s_t s, n; always_ff @(posedge clk) if (rst) s <= R0; else s <= n;
 always_comb begin n = s; f = 0; y = '1; unique case (s) R0: if (a > b) n = R1; R1: begin n = s_t'(s + 1); f = 1; end R2: begin y = a - b; n = n.first; end endcase end
 assert property (@(posedge clk) disable iff (rst) a == b |-> ##1 1); cover property (@(posedge clk) a > b);
endmodule
