module e3(input c, input [1:0] a, b, output logic [3:0] o, output logic [1:0] z);
  logic [1:0] t [0:1];
  always @* begin if (c) t[0] = a; t[1] = b; z = t[0]; end
  assign o = {t[1], t[0]};
endmodule
