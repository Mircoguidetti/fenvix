module t_cast1(input clk, input [3:0] a, b, output logic [7:0] y, output logic [4:0] z, output [7:0] w);
  always_ff @(posedge clk) begin y <= 8'(a + b); z <= 5'(a - b); end
  assign w = 8'(a + b) >> 1;
endmodule
module t_cast2(input clk, input signed [3:0] a, b, output logic [7:0] y, output [7:0] w);
  always_ff @(posedge clk) y <= 8'(a * b);
  assign w = 8'(a + b);
endmodule
module t_cast3(input clk, input [3:0] a, b, output [31:0] w, output [7:0] v);
  assign w = int'(a + b); typedef logic [7:0] b_t; assign v = b_t'(a + b);
endmodule
module t_cast4(input clk, input [3:0] a, b, output [7:0] w, v);
  assign w = 8'(~a); assign v = 8'(-a);
endmodule
module t_cast5(input clk, input [3:0] a, input [7:0] c, output [7:0] w, v);
  assign w = c + 8'(a << 2); assign v = c + 6'(a << 1);
endmodule
module t_shr1(input clk, input signed [7:0] a, input [7:0] b, input s, output [7:0] w, v, output [15:0] u);
  assign w = s ? a >>> 1 : b; assign v = (a >>> 2) + b; assign u = (a >>> 2) + b;
endmodule
module t_shr2(input clk, input signed [7:0] a, input [7:0] b, input s, output [15:0] w, v, output u);
  assign w = {8'h0, a} | (a >>> 3); assign v = $signed(a >>> 1) ; assign u = (a >>> 1) < b;
endmodule
module t_case1(input clk, input signed [3:0] a, input [5:0] b, output logic [3:0] y);
  always_comb case (a) 6'd63: y = 1; 4'sd3: y = 2; -4'sd2: y = 3; 6'd14: y = 4; default: y = 0; endcase
endmodule
module t_case2(input clk, input signed [3:0] a, input signed [5:0] b, output logic [3:0] y);
  always_comb case (a) -6'sd1: y = 1; 4'sd3: y = 2; -4'sd2: y = 3; b: y = 4; default: y = 0; endcase
endmodule
module t_div1(input clk, input signed [7:0] a, input [3:0] b, input signed [3:0] c, output [7:0] w, v, u, output [15:0] x);
  assign w = (c != 0) ? a / c : 0; assign v = (b != 0) ? a / $signed({1'b0,b}) : 0; assign u = (c != 0) ? a % c : 0; assign x = (b != 0) ? a / b : 0;
endmodule
module t_tern1(input clk, input signed [3:0] a, input signed [7:0] b, input [3:0] c, input s, output [15:0] w, v, u);
  assign w = s ? a : b; assign v = s ? a : c; assign u = s ? a : 1'b0;
endmodule
module t_red1(input clk, input [3:0] a, b, output [7:0] w, v, u);
  assign w = {a + b}; assign v = {a + b, 1'b0}; assign u = {2{a + b}};
endmodule
module t_cmp1(input clk, input [3:0] a, b, input signed [3:0] c, d, output w, v, u, x);
  assign w = (a + b) > 4'd3; assign v = (a + b) > 5; assign u = c > -1; assign x = (c + d) < 4'sd0;
endmodule
