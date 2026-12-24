//C clk=2
module c_int3(input clk, input [7:0] a, input [7:0] b, output reg [31:0] mask, output reg [31:0] m2); always @(posedge clk) begin mask <= (32'd0 - (a == b)) >> 8; m2 <= ~(a < b) >> 1; end endmodule
