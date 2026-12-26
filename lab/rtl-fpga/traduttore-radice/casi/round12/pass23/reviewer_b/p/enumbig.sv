module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum int {A=-3,B,C,D=5,E} e; e s; assign s=e'(int'(i)-3); assign y={32'(B),32'(E)}+s; assign r={32'hfffffffe,32'd6}+64'(int'(i)-3);

endmodule
