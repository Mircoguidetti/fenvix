//C clk=2
module b_pad(inout p, input oe, input o, output i); assign p = oe ? o : 1'bz; assign i = p; endmodule
module b_inout(input clk, input [1:0] oe, input [1:0] o, output [1:0] i, output reg q); wire p; b_pad u0(p, oe[0], o[0], i[0]); b_pad u1(p, oe[1], o[1], i[1]); always @(posedge clk) q <= p; endmodule
