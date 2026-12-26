module k7(input clk, input tck, input [7:0] a, output logic [7:0] o, output logic [7:0] q);
  logic en; initial en = 0; always_latch if (!tck) en = 1'b0;
  wire g = tck & en;
  always_ff @(posedge g) q <= a;
  logic [7:0] m; always_latch if (tck) m = a;
  always_ff @(posedge clk) o <= m;
endmodule
