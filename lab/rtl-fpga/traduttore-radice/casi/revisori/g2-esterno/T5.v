// silenzioso con i passi 4 e 5 del piano: registro nato nel secondo llhd-deseq, filo osservato gia' sparito
module t(input clk, input rst_n, input [3:0] x, output [3:0] y, output reg [3:0] k);
  wire rst = ~rst_n;
  reg [3:0] q = 4'd3;
  always @(posedge clk or posedge rst) if (!rst_n) q <= 4'd9; else q <= x;
  always @(posedge clk) k <= x;
  assign y = q;
endmodule
