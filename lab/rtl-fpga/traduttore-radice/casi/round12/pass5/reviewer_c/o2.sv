module o2(input ca, cb, input [7:0] d, output logic [7:0] a, b);
  wire m = ca ^ cb;
  always @(posedge m) a <= a + d;
  always @(negedge m) b <= a;
endmodule
