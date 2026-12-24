module b06_reg_z(input clk, input [3:0] a, input oe, output reg [3:0] q, output reg [3:0] r);
always @(posedge clk) begin q <= oe ? a : 4'bzzzz; r <= q + 1; end
endmodule
