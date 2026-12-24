module pad(input o, input oe, output i, inout p); assign p = oe ? o : 1'bz; assign i = p; endmodule
module q12_inout_loop(input clk, input o, input oe, output reg q); wire p, i; pad u(o, oe, i, p); always @(posedge clk) q <= i; endmodule
