module t(input c1, c2, input [7:0] a, b, input [7:0] d, output logic [7:0] y, z);
  wire [7:0] s = (a & b) | ({8{c1}} & a & b);
  always @(s) y = z; always @(posedge c2) z <= d;
endmodule
