module rm6(input clk, input [7:0] a, output logic [7:0] q, output logic h); wire [7:0] c = 8'h1; assign h = 0; always_ff @(posedge clk iff (|c[c -: 8])) q <= a; endmodule
