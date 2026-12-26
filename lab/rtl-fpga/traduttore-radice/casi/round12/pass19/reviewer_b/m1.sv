module t_k1(input clk, input a, output y1, e1); localparam logic signed [3:0] S = -4'sd1; localparam bit B = S inside {4'd15}; localparam logic [3:0] U = 15; localparam bit C = U inside {S}; assign y1 = B; assign e1 = 1; endmodule
module t_k2(input clk, input a, output logic y1, e1); parameter logic signed [3:0] S = -4'sd2; if (S inside {[-3:2]}) assign y1 = 1; else assign y1 = 0; assign e1 = 1; endmodule
module t_k3(input clk, input a, output logic y1, e1); parameter logic signed [3:0] S = -4'sd2; if (S inside {[4'd13:4'd15]}) assign y1 = 1; else assign y1 = 0; assign e1 = 1; endmodule
module t_k4(input clk, input a, output logic [15:0] y1, e1); function automatic logic [15:0] f(); logic [3:0] v [4]; v = '{1, 2, 3, 4}; v = '{v[3], v[0], v[1], v[2]}; return {v[0], v[1], v[2], v[3]}; endfunction localparam logic [15:0] K = f(); assign y1 = K; assign e1 = 16'h4123; endmodule
module t_k5(input clk, input a, output logic [15:0] y1, e1); function automatic int f(input logic [1:0] n); f = 0; repeat (n + 2'd2) f++; endfunction localparam int K = f(3); assign y1 = K; assign e1 = 1; endmodule
module t_k6(input clk, input a, output logic [15:0] y1, e1); localparam logic signed [3:0] S = -3; localparam logic [7:0] U = 1; localparam logic [15:0] K = U + S ** 2; assign y1 = K; assign e1 = 16'(1 + 13 * 13); endmodule
module t_k7(input clk, input a, output logic [15:0] y1, e1); localparam logic [1:0][1:0][3:0] K = '{default: 4'd5}; assign y1 = K; assign e1 = 16'h5555; endmodule
module t_k8(input clk, input a, output logic y1, e1); localparam logic [3:0] K = 4'b1x00; if (K == 4'b1000) assign y1 = 1; else assign y1 = 0; assign e1 = 0; endmodule
module t_k9(input clk, input a, output logic [7:0] y1, e1); localparam logic [3:0] A [2] = '{4'd9, 4'd9}; localparam logic [7:0] K = A.sum(); assign y1 = K; assign e1 = 2; endmodule
module t_k10(input clk, input a, output logic [7:0] y1, e1); function automatic logic [7:0] f(int n); case (n) inside [-2:2]: return 1; default: return 2; endcase endfunction localparam logic [7:0] K = f(-1); assign y1 = K; assign e1 = 1; endmodule
module t_k11(input clk, input a, output logic [7:0] y1, e1); function automatic int f(int n); int k; k = 0; f = (0 & g(n)); return f; endfunction function automatic int g(int n); return n; endfunction localparam int K = f(3); assign y1 = K; assign e1 = 0; endmodule
module t_k12(input clk, input a, output logic [7:0] y1, e1); localparam int K = 5; localparam bit [2:0] T [2] = '{3'd6, 3'd3}; if (T[0] + T[1] > 8) assign y1 = 1; else assign y1 = 0; assign e1 = 1; endmodule
module t_k13(input clk, input a, output logic [7:0] y1, e1); localparam logic [2:0] A = 6, B = 3; if (A + B > 3'd1) assign y1 = 1; else assign y1 = 0; assign e1 = 0; endmodule
//--
module kz #(parameter logic [7:0] P = 0)(output [7:0] o); assign o = P; endmodule
module t_k14(input clk, input a, output [7:0] y1, e1, y2, e2, y3, e3); localparam logic signed [3:0] S = -3; localparam logic [7:0] U = 1; kz #(.P(U + S ** 2)) k(y1); assign e1 = 8'(1 + 13 * 13); kz #(.P({<<{4'b0011}})) k2(y2); assign e2 = 8'b1100_0000; kz #(.P(S inside {4'd13} ? 7 : 8)) k3(y3); assign e3 = 7; endmodule
module t_k15(input clk, input a, output [7:0] y1, e1); localparam logic [7:0] K = {<<{4'b0011}}; assign y1 = K; assign e1 = 8'hc0; endmodule
