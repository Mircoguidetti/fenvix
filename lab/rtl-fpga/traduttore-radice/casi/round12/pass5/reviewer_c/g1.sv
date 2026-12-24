module g1(input clk, input [7:0] d, output logic [7:0] a, b, c);
  logic dv, x, go;
  always @(posedge clk) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  wire m = dv ^ x;
  always @(posedge m) begin go = ~go; a <= a + d; end
  always @(posedge go) c <= c + 1;
  always @(negedge m) b <= a;
endmodule
