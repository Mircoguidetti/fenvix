module g8(input clk, input [7:0] d, output logic [7:0] a, b, output logic s);
  logic dv, x;
  always @(posedge clk) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  assign s = dv ^ x; wire m2;
  buf(m2, s);
  always @(posedge s) a <= a + d;
  always @(negedge m2) b <= a;
endmodule
