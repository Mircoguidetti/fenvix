
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum int {A, B, C} t_t; t_t x; always_ff @(posedge clk) x <= c ? A : C; assign o = x inside {A, B}; assign e = x == A;
endmodule
