module g4(input clk, input en, input [7:0] d, output logic [7:0] a, b);
  logic dv, x;
  always @(posedge clk) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  wire m = dv ^ x;
  always @(posedge m iff en) a <= a + d;
  always @(negedge m iff d[0]) b <= a;
endmodule
