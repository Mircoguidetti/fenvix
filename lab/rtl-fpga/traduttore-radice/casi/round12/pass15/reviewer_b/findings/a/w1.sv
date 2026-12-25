module t_g1(input clk, input a, output y, z); assign y = (a === 1'bz) ? 1'b1 : a; assign z = a !== 1'bz; endmodule //SIM a=0;a=1 -> y,z
module t_g2(input clk, input a, e, output y, z); wire p; assign p = e ? a : 1'bz; assign y = (p === 1'bz); assign z = (p === 1'bz) ? 1'b1 : p; endmodule //SIM a=0,e=0;a=0,e=1;a=1,e=1 -> y,z
module t_g3(input clk, input [7:0] a, output logic y); logic [7:0] r; always_ff @(posedge clk) r <= a; always_comb if (r === 8'hzz) y = 1; else y = 0; endmodule //SIM clk=0,a=0;clk=1;clk=0,a=3;clk=1 -> y
module t_g4(input clk, input [7:0] a, output logic y); always_comb case (a) 8'hzz: y = 1; default: y = 0; endcase endmodule //SIM a=0;a=1 -> y
module t_g5(input clk, input [2:0] s, output logic [3:0] y); always_comb if (s == 3'b10z) y = 1; else y = 2; endmodule //SIM s=4;s=5;s=1 -> y
module t_g6(input clk, input [2:0] s, output logic [3:0] y); always_comb if (s == 3'b10x) y = 1; else y = 2; endmodule //SIM s=4;s=5;s=1 -> y
module t_g7(input clk, input [2:0] s, output logic [3:0] y); always_comb if (s === 3'b10x) y = 1; else y = 2; endmodule //SIM s=4;s=5;s=1 -> y
module pad(input oe, o, inout io, output i); assign io = oe ? o : 1'bz; assign i = (io === 1'bz) ? 1'b1 : io; endmodule
module t_g8(input clk, input oe1, o1, oe2, o2, output i1, i2); wire b; pad u(oe1, o1, b, i1); pad v(oe2, o2, b, i2); endmodule //SIM oe1=0,oe2=0,o1=0,o2=0;oe1=1;o1=1 -> i1,i2
