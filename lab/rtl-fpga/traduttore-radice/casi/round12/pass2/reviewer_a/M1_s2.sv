module M1_s2(input clk, input [3:0] a, input [3:0] b, output reg any, output reg [3:0] c, output reg [2:0] r);
  // y dipende da en, che ha un valore iniziale; l'avviso parla di p e k
  reg [7:0] m; reg en; initial en = 1; always @(posedge clk) en <= 1;
  reg p, k; initial p = k; initial k = 1; always @(posedge clk) c <= {c[2:0], p};
  always @* begin m[3:0] = a & b & {4{en}}; any = |m; m[0] = 0; r = m[3:1]; end
endmodule
