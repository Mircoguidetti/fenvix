module latarr(input en, input a, input [3:0] d, output [3:0] q);
  reg [3:0] m [0:1];
  always @* if (en) m[a] = d;
  assign q = m[0] ^ m[1];
endmodule
