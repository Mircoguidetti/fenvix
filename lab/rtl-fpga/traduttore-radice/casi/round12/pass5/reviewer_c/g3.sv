module g3(input clk, input [7:0] d, output logic [7:0] a, b);
  logic dv, x;
  always @(posedge clk) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  wire m = dv ^ x;
  always @(posedge m) a <= a + d;
  always @(negedge m, negedge m) b <= a;
endmodule
