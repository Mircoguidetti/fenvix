module j08_tern_dead_bit #(parameter D = 0)(input clk, input [3:0] x, output reg q); wire t = (D == 0) ? x[0] : x[D - 1]; always @(posedge clk) q <= t; endmodule
