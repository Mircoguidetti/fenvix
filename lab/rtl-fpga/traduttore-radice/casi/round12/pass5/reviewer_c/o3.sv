module o3(input ca, input en, input [7:0] d, output logic [7:0] a, b, output logic t);
  logic l; wire g = ca & l;
  always_latch if (!ca) l = en;
  always @(posedge g) a <= a + d;
  always @(negedge g) b <= a;
  always @(posedge ca) t <= a[0] ^ b[0];
endmodule
