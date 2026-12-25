module pad(input oe, o, inout io, output i); assign io = oe ? o : 1'bz; assign i = (io === 1'bz) ? 1'b1 : io; endmodule
module t_g8(input clk, input oe1, o1, oe2, o2, output i1, i2); wire b; pad u(oe1, o1, b, i1); pad v(oe2, o2, b, i2); endmodule //SIM oe1=0,oe2=0,o1=0,o2=0;oe1=1;o1=1 -> i1,i2
