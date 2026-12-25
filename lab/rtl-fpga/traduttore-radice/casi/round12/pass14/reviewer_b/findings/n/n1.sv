module t_n1(input clk, input [7:0] friend, input [7:0] \bus[3] , input [3:0] \a.b , output reg [7:0] register, output reg [7:0] \q+1 , output [7:0] char, output reg [7:0] double, template); //CLK clk=2
reg [7:0] \char.x ; reg [7:0] q__Vdly, __Vdly__q, q; always @(posedge clk) begin register <= friend; \q+1 <= \bus[3] + \a.b ; \char.x <= friend ^ register; q__Vdly <= q; __Vdly__q <= q__Vdly; q <= friend; double <= __Vdly__q; template <= q__Vdly; end assign char = \char.x ; endmodule
module t_n2(input clk, input [7:0] d, output [7:0] o, p); //CLK clk=2
reg [7:0] \u.q ; sn u(clk, d, o); always @(posedge clk) \u.q <= d + 1; assign p = \u.q ^ u.q; endmodule
module sn(input clk, input [7:0] d, output [7:0] o); reg [7:0] q; always @(posedge clk) q <= d ^ 3; assign o = q; endmodule
module t_n3(input clk, input [7:0] d, output [7:0] o); //CLK clk=2
reg [7:0] u__DOT__q, u_q, x_1, x_2; sn u(clk, u__DOT__q, o); always @(posedge clk) begin u__DOT__q <= d; end endmodule
module t_n4(input clk, input [7:0] d, output [7:0] o, output reg [7:0] __Vfoo); //CLK clk=2
reg [7:0] __Vtemp_1; reg [7:0] __Vconst; always @(posedge clk) begin __Vtemp_1 <= d; __Vconst <= __Vtemp_1 ^ d; __Vfoo <= __Vconst; end assign o = __Vconst; endmodule
module t_n5(input clk, input [7:0] d, output reg [7:0] Q, q, output [7:0] o); //CLK clk=2
reg [7:0] a, A; always @(posedge clk) begin q <= d; Q <= q; a <= Q; A <= a ^ q; end assign o = a - A; endmodule
module t_n7(input clk, input [7:0] d, output reg [7:0] o); //CLK clk=2
generate genvar i; for (i = 2; i > -2; i = i - 1) begin : \g[x] reg [7:0] r; always @(posedge clk) r <= (i == 2) ? d : \g[x] [i + (i < 2)].r + i; end endgenerate always @(posedge clk) o <= \g[x] [-1].r; endmodule
