module d12(input clka, clkb, en, input [7:0] d, output logic [7:0] q, r);
  logic [7:0] m [4]; always_ff @(posedge clka) if (en) m[d[1:0]] <= d; always_ff @(posedge clkb iff (m[d[3:2]] > 8'd100 && clka == 0) or negedge en) if (!en) q <= 0; else q <= q + 1; assign r = m[0];
endmodule
