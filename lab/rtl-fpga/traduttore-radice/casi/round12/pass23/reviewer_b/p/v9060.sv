module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [95:0] t; assign t={32'(a>=b)<<31, w, 32'(a<b)<<31}; assign y=t[95:32]; assign r={a>=b,31'd0,w};

endmodule
