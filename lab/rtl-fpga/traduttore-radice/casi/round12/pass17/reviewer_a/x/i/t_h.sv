module t_h(input clk, input [3:0] a, output logic o); typedef enum logic [3:0] {A=1,B=4,C=7} e; e x; assign x = e'(a); assign o = x inside {A, C}; endmodule
