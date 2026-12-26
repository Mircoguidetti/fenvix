module n0(input clk, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) y<=a^y; endmodule
module n1(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n0 u(clk,a,p); n0 v(clk,p,y); endmodule
module n2(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n1 u(clk,a,p); n1 v(clk,p,y); endmodule
module n3(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n2 u(clk,a,p); n2 v(clk,p,y); endmodule
module n4(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n3 u(clk,a,p); n3 v(clk,p,y); endmodule
module n5(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n4 u(clk,a,p); n4 v(clk,p,y); endmodule
module n6(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n5 u(clk,a,p); n5 v(clk,p,y); endmodule
module n7(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n6 u(clk,a,p); n6 v(clk,p,y); endmodule
module n8(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n7 u(clk,a,p); n7 v(clk,p,y); endmodule
module n9(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n8 u(clk,a,p); n8 v(clk,p,y); endmodule
module n10(input clk, input [7:0] a, output [7:0] y); wire [7:0] p; n9 u(clk,a,p); n9 v(clk,p,y); endmodule
module t(input clk, input [7:0] a, output [7:0] y); n10 u(clk,a,y); endmodule