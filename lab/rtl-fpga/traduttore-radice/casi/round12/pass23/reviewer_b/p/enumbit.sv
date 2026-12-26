module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum bit [3:0] {A=4'd9,B,C[3],D=2} e; assign y={A,B,C0,C2,D}; assign r=20'h9abd2;

endmodule
