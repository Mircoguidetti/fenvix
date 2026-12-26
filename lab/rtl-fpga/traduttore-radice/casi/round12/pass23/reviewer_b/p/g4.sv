module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef enum logic [8:0] {A=8'd200+8'd100,B} e; assign y={A,B}; assign r={9'd300,9'd301};

endmodule
