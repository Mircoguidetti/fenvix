module h4(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
for (genvar i = 0; i < 4; i++) begin : g logic [7:0] x; if (i == 0) always_ff @(posedge clk) x <= a; else always_ff @(posedge clk) x <= g[i-1].x + b; end
assign q = g[3].x; assign r = g[1].x; for (genvar i = 0; i < 8; i += 2) begin always_ff @(posedge clk) s[i +: 2] <= {a[i], b[7 - i]}; end
endmodule
