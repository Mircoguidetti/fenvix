module mac(input clk, input signed [3:0] a, b, input signed [11:0] c, output logic signed [15:0] s, output logic signed [11:0] q);
logic signed [11:0] r; always_ff @(posedge clk) r <= r + a*b; assign s = r + c; always_ff @(posedge clk) q <= a*b + c;
endmodule
