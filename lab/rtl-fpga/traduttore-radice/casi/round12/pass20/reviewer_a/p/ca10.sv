
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic [1:0] {A, B, C, D} e_t; e_t x; assign x = e_t'(a); assign o = x == B; assign e = a[1:0] == 1;
endmodule
