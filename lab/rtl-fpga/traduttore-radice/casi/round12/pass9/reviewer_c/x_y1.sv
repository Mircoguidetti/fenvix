module cell1(input clk, rst_n, input [3:0] g, input [7:0] a, output logic [7:0] q);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= 0; else q <= q + a;
 a1: assert property (@(posedge clk) disable iff (!rst_n) $onehot0(g)) else $error("grants %m");
endmodule
module y1(input clk, rst_n, input [3:0] g, input [7:0] a, output [7:0] q, r); cell1 d(clk, rst_n, g, a, q); cell1 e(clk, rst_n, ~g, ~a, r); endmodule
