module M1_s4(input clk, input rst, input [3:0] a, input [3:0] b, output reg any, output reg [2:0] r);
  reg [3:0] ar; always @(posedge clk or posedge rst) if (rst) ar <= 0; else ar <= a;    // un registro qualsiasi con il reset attivo alto
  reg [7:0] m; always @* begin m[3:0] = ar & b; any = |m; m[0] = 0; r = m[3:1]; end
endmodule
