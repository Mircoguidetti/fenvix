module t_kpow(input clk, input a, output logic [15:0] y1, e1); localparam logic signed [3:0] S = -3; localparam logic [7:0] U = 1; localparam logic [15:0] K = U + S ** 2; logic signed [3:0] s; assign s = -4'sd3; assign y1 = K; assign e1 = 170; endmodule
module t_kx(input clk, input a, output logic y1, e1); localparam logic [3:0] K = 4'b1x00; if (K == 4'b1000) assign y1 = 1; else assign y1 = 0; assign e1 = 0; endmodule
module t_kx2(input clk, input a, output logic y1, e1); localparam logic [3:0] K = 4'b1x00; localparam bit B = K == 4'b1000; assign y1 = B; assign e1 = 0; endmodule
