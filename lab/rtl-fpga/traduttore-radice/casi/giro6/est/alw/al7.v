// due blocchi sulla stessa riga, uno vivo; macro
`define C(x) always @(*) x = 1'b1;
module al7(input clk, input a, output reg [2:0] q);
  reg y, z, w;
  `C(y) always @(*) z = a; `C(w)
  always @(posedge clk) q <= {y,z,w};
endmodule
