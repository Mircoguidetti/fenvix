module t_str(input clk, input [7:0] a, output [7:0] y); parameter string S = "abc"; localparam logic [7:0] C = S[0]; assign y = a ^ C; endmodule
module t_str2(input clk, input [7:0] a, output [7:0] y); c #(.S("xyz")) u(a,y); endmodule
module c #(parameter string S = "abc", parameter P = S[1] + 8'd1)(input [7:0] a, output [7:0] y); if (S[0] == "x") assign y = a ^ P; else assign y = a; endmodule
module t_fret(input clk, input en, input [7:0] a, output logic [7:0] y, output logic [7:0] e);
 function [7:0] f(input en, input [7:0] a); if (en) f = a; endfunction
 always @(posedge clk) y <= f(en,a);
 logic [7:0] h = 0; always @(posedge clk) begin if (en) begin h = a; end e <= h; end endmodule
module t_cnt(input clk, input en, input [7:0] a, output logic [7:0] y, output logic [7:0] e);
 function [7:0] f(input [7:0] a); integer n; begin n = n + 1; f = a + n[7:0]; end endfunction
 always @(posedge clk) y <= f(a);
 logic [7:0] h = 0; always @(posedge clk) begin h = h + 1; e <= a + h; end endmodule
module so(input [3:0] a, output signed [3:0] o); assign o = a; endmodule
module t_sout(input [3:0] a, output [7:0] y, output [7:0] e); wire signed [7:0] w; so u(a, w); assign y = w; assign e = {{4{a[3]}}, a}; endmodule
module si(input signed [7:0] a, output [7:0] o); assign o = a; endmodule
module t_sin(input signed [3:0] a, output [7:0] y, output [7:0] e); si u(a, y); assign e = {{4{a[3]}}, a}; endmodule
module t_vedge(input clk, input [1:0] c, input [7:0] a, output logic [7:0] y); always @(posedge c) y <= a; endmodule
module t_uc(input [1:0] a, output logic [7:0] y, output logic [7:0] e); always_comb begin y = 9; unique case (1'b1) a[0]: y = 1; a[1]: y = 2; default: y = 3; endcase e = a[0] ? 1 : a[1] ? 2 : 3; end endmodule
module t_fc(input clk, input [1:0] a, output logic [7:0] y, output logic [7:0] e); always_comb begin y = 9; (* full_case, parallel_case *) case (1'b1) a[0]: y = 1; a[1]: y = 2; endcase e = a[0] ? 1 : a[1] ? 2 : 9; end endmodule
module t_fc2(input clk, input [1:0] a, output logic [7:0] y, output logic [7:0] e); always_comb begin y = 9; case (1'b1) // synopsys full_case parallel_case
 a[0]: y = 1; a[1]: y = 2; endcase e = a[0] ? 1 : a[1] ? 2 : 9; end endmodule
module t_pi(input clk, input [1:0] a, output logic [7:0] y, output logic [7:0] e); always_comb begin y = 9; priority if (a[0]) y = 1; else if (a[1]) y = 2;  e = a[0] ? 1 : a[1] ? 2 : 9; end endmodule
module t_u0c(input clk, input [1:0] a, input [1:0] b, output logic [7:0] y, output logic [7:0] e); always_comb begin y = 9; unique0 case (a) b: y = 1; 2'd1: y = 2; endcase e = a==b ? 1 : a==1 ? 2 : 9; end endmodule
module t_ucz(input clk, input [3:0] a, output logic [7:0] y, output logic [7:0] e); always_comb begin y = 9; unique casez (a) 4'b1???: y = 1; 4'b?1??: y = 2; 4'b??1?: y=3; endcase e = a[3] ? 1 : a[2] ? 2 : a[1]?3:9; end endmodule
