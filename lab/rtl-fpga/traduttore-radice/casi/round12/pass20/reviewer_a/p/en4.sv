
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic signed [3:0] {A = -2, B, C} t_t; t_t x; assign x = c ? A : C; assign o = x; assign e = c ? 32'hfffffffe : 0;
endmodule
