module n3(input clk, input [3:0] a, output logic [3:0] q, output logic [3:0] z);
  wire off = 0; wire hi = ~off; logic x; always @(posedge hi) x <= 1;
  logic [3:0] m [4]; initial begin for (int i=0;i<4;i++) if (hi) m[i] = i[3:0]*3; else m[i] = 0; end
  always_ff @(posedge clk) q <= m[a[1:0]] + x; assign z = q;
endmodule
