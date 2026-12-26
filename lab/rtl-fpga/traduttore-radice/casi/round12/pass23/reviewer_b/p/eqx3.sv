module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam P=8'bxxxx_0000; assign y={a===P,(a[0]!==1'bx)?8'd5:8'd6}; assign r=5;

endmodule
