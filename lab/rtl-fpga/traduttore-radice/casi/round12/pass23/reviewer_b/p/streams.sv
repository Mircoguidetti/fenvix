module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={<<4{a,b}}; assign r={b[3:0],b[7:4],a[3:0],a[7:4],48'b0};

endmodule
