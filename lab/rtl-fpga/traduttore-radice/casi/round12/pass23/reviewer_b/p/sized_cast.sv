module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={4'(a+b), 9'(a+b), 16'(sa), 16'(a), 12'(signed'(a)), int'(sa)}; assign r={4'(a+b), {1'b0,a}+{1'b0,b}, {8{sa[7]}},sa, 8'b0,a, {4{a[7]}},a, {24{sa[7]}},sa};

endmodule
