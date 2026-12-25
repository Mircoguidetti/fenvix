module t_ya(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a & ~a) != 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yb(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = a < 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yc(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = a >= 16'd0 ? 1'b0 : en; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yd(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a == b) && (a != b); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_ye(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a > b) && (a < b); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yf(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a ^ a) != 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yg(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a - a) != 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yh(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a & 16'h00ff) > 16'h00ff; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yi(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a >> 16) != 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yj(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a / 16'd1) != a; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yk(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = {a,b} != {a,b}; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yl(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a | ~a) != 16'hffff; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_ym(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a + b) != (b + a); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yn(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a % 1) != 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yo(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = ~|{a,1'b1}; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yp(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = &{a,1'b0}; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yq(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = ^{a,a}; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yr(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a[7:0]*0) != 0; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_ys(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = a[15] & ~|a; always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yt(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a > 16'hffff); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yu(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = ({1'b0,a} > 17'h1ffff); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yv(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (a == b) & ~(b == a); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
module t_yw(input clk, input en, input [15:0] a, b, output logic o, o2); logic v; initial v = 1; always @* v = (en ? a : b) != (en ? a : b); always_ff @(posedge clk) o <= v; assign o2 = v; endmodule
