
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic [3:0] {A[3], B = 7, C[2:3]} t_t; assign o = {A0, A1, A2, B, C2, C3}; assign e = 24'h012789;
endmodule
