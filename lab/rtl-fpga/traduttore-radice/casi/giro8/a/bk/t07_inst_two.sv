module ff(input ck, input [3:0] d, output reg [3:0] q); initial q = 4'd3; always @(posedge ck) q <= d; endmodule
module t07_inst_two(input clk, input clkb, input [3:0] a, output [3:0] q); wire [3:0] x; ff u0(clk, a, x); ff u1(.ck(clkb), .d(x + 4'd1), .q(q)); endmodule
