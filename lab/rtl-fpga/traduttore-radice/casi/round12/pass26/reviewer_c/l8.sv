module l8(input clk, en, input [7:0] a, b, output logic [7:0] q, r, s);
logic sel; always_ff @(negedge clk) sel <= a[0]; wire ck = sel ? clk : en;
always_ff @(posedge ck) q <= q + 1; assign r = {8{ck}}; always_ff @(posedge ck or posedge a[7]) if (a[7]) s <= 0; else s <= s + 1;
endmodule
