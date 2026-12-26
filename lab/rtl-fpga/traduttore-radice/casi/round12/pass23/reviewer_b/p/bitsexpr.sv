module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={8'($bits(a+w)),8'($bits({a,b})),8'($bits(a==b)),8'($bits(4'(w)))}; assign r={8'd32,8'd16,8'd1,8'd4};

endmodule
