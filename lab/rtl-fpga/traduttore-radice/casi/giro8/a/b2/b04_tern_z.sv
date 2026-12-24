module b04_tern_z(input clk, input [3:0] a, input oe, output [3:0] y, output reg [3:0] q);
assign y = oe ? a : 4'bz; always @(posedge clk) q <= y;
endmodule
