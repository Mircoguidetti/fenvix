// en2 next N
module t(input clk, input [7:0] a, output logic [7:0] g, h); typedef enum logic [2:0] {A=1,B=3,C=6} e; e x; assign x = a[0] ? A : a[1] ? B : C;
assign g = x.next(2); assign h = x == A ? C : x == B ? A : B; endmodule
