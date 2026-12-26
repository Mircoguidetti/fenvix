module k7(input clk, input clkb, input [7:0] d, output logic [7:0] q1, q2, input we, input [3:0] a, b);
logic [7:0] m [16]; always_ff @(posedge clk) if (we) m[a] <= d; always_ff @(posedge clkb) q2 <= m[b]; logic t; always_ff @(posedge clk) t <= ~t; logic s1, s2, s3; always_ff @(posedge clkb) {s3, s2, s1} <= {s2, s1, t}; assign q1 = {7'd0, s3 ^ s2};
endmodule
