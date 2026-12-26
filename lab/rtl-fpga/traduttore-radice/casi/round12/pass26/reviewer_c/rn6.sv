module rn6(input clk, input [7:0] a, output logic [7:0] q, output logic h); wire [7:0] k0 = 0; assign h = 0; always_ff @(posedge clk iff (|((8'd3/k0)+8'd1))) q <= a; endmodule
