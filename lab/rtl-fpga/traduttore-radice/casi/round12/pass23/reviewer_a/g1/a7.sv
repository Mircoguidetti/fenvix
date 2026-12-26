//# a7
module t(input clk, input [15:0] a, output [31:0] o, output [15:0] p); typedef enum logic [3:0] {A[3] = 2, B[0:1] = 9, C} e; e x; assign x = e'(a[3:0]); assign o = {A0, A1, A2, B0, B1, C, x == A2}; assign p = {x.num(), x.first(), x.last()}; endmodule
