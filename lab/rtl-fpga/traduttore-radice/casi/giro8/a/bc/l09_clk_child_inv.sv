module cb(input a, output y); assign y = ~a; endmodule
module l09_clk_child_inv(input clk, input [3:0] d, output reg [3:0] q, r); wire a; cb u(clk, a); always @(posedge a) q <= d; always @(posedge clk) r <= q; endmodule
