module n5(input clk, input [3:0] a, input [1:0] s, output logic [3:0] q, z);
  wire off = 0; wire hi = ~off; always @(posedge hi) z <= z + 1;
  real r; initial r = 1.0; string st; initial st = "a"; 
  always_ff @(posedge clk) q <= q + a;
  always @(posedge clk) if (off) begin #0; $display("%s", st); end
endmodule
