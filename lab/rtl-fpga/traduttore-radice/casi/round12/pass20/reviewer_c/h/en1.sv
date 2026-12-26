module t_en1(input clk, input [1:0] a, output [7:0] o, p); typedef enum logic [2:0] {A, B, C} e; e x; assign x = e'(a); assign o = x + 7; assign p = {x == C, x.next() == A, ~x}; endmodule
