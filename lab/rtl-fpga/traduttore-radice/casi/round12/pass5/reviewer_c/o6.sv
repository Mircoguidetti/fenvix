module o6(input ca, input [7:0] d, output logic [7:0] a, b, output logic f);
  // written on the glitch, read by the clock itself
  logic dv, x;
  always @(posedge ca) dv = ~dv;
  always @(posedge dv)  x  = ~x;
  wire m = dv ^ x;
  always @(posedge m) a <= a + d;
  always @(posedge ca) b <= a;
  always @(negedge m) f <= ~f;
endmodule
