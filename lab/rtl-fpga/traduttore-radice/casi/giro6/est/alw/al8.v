// legge solo una memoria/array costante o un initial
module al8(input clk, input a, output reg [2:0] q);
  reg y, z, w; reg k; initial k = 1'b1; wire n = 1'b1;
  always @(*) y = k;
  always @(*) z = n;
  always @(*) if (1'b0) w = a; else w = 1'b1;
  always @(posedge clk) q <= {y,z,w};
endmodule
