module e2(input c, input [1:0] a, b, output logic [3:0] o, output logic [1:0] z);
  logic [3:0] t;
  always @* begin if (c) t[1:0] = a; t[3:2] = b; z = t[3:2]; end
  assign o = t;
endmodule
