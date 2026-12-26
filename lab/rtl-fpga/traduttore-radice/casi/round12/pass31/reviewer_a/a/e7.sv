module t(input clk, input [7:0] a, d, output logic [7:0] y, z);
  wire [7:0] w = a * 0; logic e; initial e = 1;
  always @(posedge w[0] or w) y = d; 
  wire k = (a > 5) & (a < 3);
  always @(k) if (d[0]) z = d; else z = ~d;
endmodule
