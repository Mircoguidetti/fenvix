module h09_neq_z_if(input clk, input v, input [3:0] a, output reg [3:0] q); always @(posedge clk) if (v !== 1'bz) q <= a; endmodule
