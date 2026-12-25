module t_e6(input clk, input [7:0] d, output reg [7:0] q); //CLK clk=2
wire n, p; not #1 (n, clk); and (p, clk, n); always @(posedge p) q <= d; endmodule
