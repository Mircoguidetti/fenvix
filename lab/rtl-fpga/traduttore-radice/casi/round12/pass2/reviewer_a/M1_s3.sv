module M1_s3(input clk, input [3:0] a, input [3:0] b, output reg any, output reg [2:0] r, output reg [3:0] q, output reg z);
  // un processo che scrive due cose: l'avviso (indice oltre la fine) e' su z, la differenza su any
  reg [7:0] m; reg [4:0] v;
  always @* begin v = {b[0], a}; z = v[b[2:0]]; m[3:0] = a & b; any = |m; m[0] = 0; r = m[3:1]; end
  always @(posedge clk) q <= a;
endmodule
