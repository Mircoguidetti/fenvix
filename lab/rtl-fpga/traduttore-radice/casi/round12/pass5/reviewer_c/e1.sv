module e1(input c, input [1:0] a, b, input [0:0] i, output logic [3:0] o);
  logic [1:0] t [0:1]; logic [1:0] z;
  always @* begin if (c) t[0] = a; t[1] = b; z = t[1]; end
  assign o = {t[1] ^ z, t[0]};
endmodule
