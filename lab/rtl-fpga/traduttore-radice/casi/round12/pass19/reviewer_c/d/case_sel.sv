module dec(input [9:0] k, input [7:0] d, output reg [7:0] q);
  parameter P = 1;
  always_comb case (k[P*4 +: 8]) 8'h2a: q = d; default: q = 0; endcase
endmodule
module t(input [7:0] d, output [7:0] q);
  dec u(10'h2a5, d, q);
endmodule
