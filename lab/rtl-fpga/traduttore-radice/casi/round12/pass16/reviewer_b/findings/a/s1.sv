module t_cx1(input [1:0] s, input [3:0] a, output logic [3:0] y); always_comb begin y = 0; case (s) 2'b1x: y = a; 2'b01: y = 4'd7; default: y = 4'd9; endcase end endmodule //S s=0,a=5;s=1;s=2;s=3 //O y //W 9 7 9 9
module t_cx2(input [1:0] s, input [3:0] a, output logic [3:0] y); always_comb begin y = 0; casez (s) 2'b1x: y = a; 2'b0?: y = 4'd7; default: y = 4'd9; endcase end endmodule //S s=0,a=5;s=1;s=2;s=3 //O y //W 7 7 9 9
module t_cx3(input [1:0] s, output y, z); assign y = s === 2'b1x; assign z = s !== 2'bxx; endmodule //S s=0;s=1;s=2;s=3 //O y,z //W y=0 z=1 always
module t_cx4(input [1:0] s, input [3:0] a, output logic [3:0] y); always_comb case (s) 2'bzz: y = a; 2'b01: y = 4'd7; default: y = 4'd9; endcase endmodule //S s=0,a=5;s=1;s=2;s=3 //O y //W 9 7 9 9
module t_wx1(input [1:0] s, output y, z); assign y = s ==? 2'b1x; assign z = s !=? 2'b?1; endmodule //S s=0;s=1;s=2;s=3 //O y,z //W 01 00 11 10
module t_in1(input [2:0] s, output y); assign y = s inside {3'b1x0, [1:2]}; endmodule //S s=0;s=1;s=2;s=3;s=4;s=5;s=6;s=7 //O y //W 0 1 1 0 1 0 1 0
module t_bs1(input clk, input [2:0] i, input [3:0] d, output logic [7:0] v); initial v = 0; always_ff @(posedge clk) v[i -: 4] <= d; endmodule //S clk=0,i=1,d=15;clk=1 //O v //W 0 3
module t_bs2(input clk, input [2:0] i, input [3:0] d, output logic [7:4] v); initial v = 0; always_ff @(posedge clk) v[i] <= d[0]; endmodule //S clk=0,i=2,d=15;clk=1;clk=0,i=5;clk=1 //O v //W 0 0 0 2
module t_bs3(input clk, input [2:0] i, input [3:0] d, output logic [3:0] y); logic [3:0] m[4:7]; initial m = '{default:0}; always_ff @(posedge clk) m[i] <= d; assign y = m[6]; endmodule //S clk=0,i=2,d=15;clk=1;clk=0,i=6;clk=1 //O y //W 0 0 0 f
module t_bs4(input clk, input [2:0] i, input [3:0] d, output logic [0:7] v); initial v = 0; always_ff @(posedge clk) v[i +: 4] <= d; endmodule //S clk=0,i=6,d=6;clk=1 //O v //W 0 1
module t_sl1(input clk, input a, output logic y, output logic [3:0] n); always @(a) y = a & clk; always @(posedge clk) n <= n + a; endmodule //S clk=0,a=1;clk=1;a=0;a=1 //O y,n //W y: 0 0 0 1
module t_fs1(input clk, input a, input [3:0] d, output logic [3:0] y); function [3:0] f(input x, input [3:0] e); reg [3:0] t; begin if (x) t = e; f = t; end endfunction always @(posedge clk) y <= f(a, d); endmodule //S clk=0,a=1,d=5;clk=1;clk=0,a=0,d=3;clk=1 //O y //W 0 5 5 5
module t_fs2(input clk, input a, input [3:0] d, output logic [3:0] y); function [3:0] f(input x); static logic [3:0] c = 2; c = c + 1; f = x ? c : 0; endfunction always @(posedge clk) y <= f(a); endmodule //S clk=0,a=1,d=5;clk=1;clk=0;clk=1 //O y //W 0 3 3 4
module t_gt1(input [1:0] s, output y, z); assign y = s < 2'b1x; assign z = &{s, 1'bx}; endmodule //S s=0;s=1;s=2;s=3 //O y,z //W y=x, z=0 or x
module t_and(input a, output y, z); assign y = a & 1'bz; assign z = a | 1'bx; endmodule //S a=0;a=1 //O y,z //W y 0 x  z x 1
