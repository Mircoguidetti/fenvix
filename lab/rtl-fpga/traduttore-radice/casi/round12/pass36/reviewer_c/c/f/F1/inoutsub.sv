module pad(inout wire p, input o, oe, output i); assign p = oe ? o : 1'bz; assign i = p; endmodule
module t(input logic [1:0] o, oe, output logic [1:0] i); wire b; pad a0(b, o[0], oe[0], i[0]); pad a1(b, o[1], oe[1], i[1]); endmodule
