module n6(input clk, input [3:0] a, output logic [3:0] q, z);
  wire off = 0; wire hi = ~off;
  initial z = hi ? 4'd3 : 4'd9;
  always_ff @(posedge clk) q <= q + a + z;
endmodule
