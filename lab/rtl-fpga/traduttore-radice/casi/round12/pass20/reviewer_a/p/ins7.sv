
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic [1:0] {A, B, C} t_t; t_t x; assign x = t_t'(a[1:0]); assign o = x inside {A, B}; assign e = a[1:0] < 2;
endmodule
