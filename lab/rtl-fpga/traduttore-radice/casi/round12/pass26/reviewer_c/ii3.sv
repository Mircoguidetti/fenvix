module ii3(input clk, en, input [7:0] a, output logic [7:0] q); logic r; always @(posedge clk) r <= a[0]; always @(posedge clk or posedge r iff en) if (r) q <= 0; else q <= q + a; endmodule
