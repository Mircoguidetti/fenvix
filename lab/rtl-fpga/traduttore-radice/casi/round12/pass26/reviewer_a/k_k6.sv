module k6(input clk, input tck, input [7:0] a, output logic [7:0] o, output logic [7:0] q);
  logic en; initial en = 0; always_latch if (!tck) en = 1'b0;
  wire g = tck & en;
  always_ff @(posedge g) q <= a;
  always_ff @(posedge clk) o <= o + (tck ? a : 8'd1);
endmodule
