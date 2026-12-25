module t_x1(input clk, input [2:0] s, output logic [3:0] y); always_comb casez (s) 3'b1x0: y = 1; 3'b0?1: y = 2; default: y = 3; endcase endmodule //SIM s=4;s=6;s=1;s=3;s=0 -> y
module t_x2(input clk, input [2:0] s, output logic [3:0] y); always_comb case (s) 3'b1x0: y = 1; 3'b0z1: y = 2; default: y = 3; endcase endmodule //SIM s=4;s=6;s=1;s=3;s=0 -> y
module t_x3(input clk, input [2:0] s, output logic y, z, w); assign y = s == 3'b1x0; assign z = s != 3'b1x0; assign w = s ==? 3'b1x0; endmodule //SIM s=4;s=6;s=1 -> y,z,w
module t_x4(input clk, input [2:0] s, output logic [3:0] y); always_comb if (s == 3'b10x) y = 1; else y = 2; endmodule //SIM s=4;s=5;s=1 -> y
module t_x5(input clk, input [2:0] s, input [7:0] a, output logic [7:0] y); always_comb y = s[0] ? 8'hxx : a; endmodule //SIM s=1,a=5;s=0 -> y
module t_x6(input clk, input [2:0] s, input [7:0] a, output logic y, z); assign y = (a === 8'hx5); assign z = (a !== 8'bz); endmodule //SIM a=5;a=0;a=0x15 -> y,z
module t_x7(input clk, input [3:0] a, b, output logic [7:0] y); wire [3:0] q = a / b; always_comb if (q == q) y = 1; else y = 2; endmodule //SIM a=1,b=0;b=1 -> y
module t_x8(input clk, input [1:0] a, output logic [7:0] y); always_comb y = f(a); function automatic [7:0] f(input [1:0] a); case (a) 0: f = 1; 1: f = 2; endcase endfunction endmodule //SIM a=0;a=1;a=2;a=3 -> y
module t_x9(input clk, input [7:0] a, output logic y, z, w); assign y = a > -1; assign z = $signed(a) > -1; assign w = a - 1 < 0; endmodule //SIM a=0;a=255 -> y,z,w
