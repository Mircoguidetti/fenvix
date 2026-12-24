module t(input clk, input [1:0] i, input [3:0] we, input [31:0] d, output [127:0] y);
 logic [3:0][3:0][7:0] m;     // 4 rows of 4 bytes: a block for each byte lane, the row changes
 for (genvar b=0; b<4; b++) always_comb begin
  for (int r=0; r<4; r++) m[r][b] = 8'h00;
  if (we[b]) m[i][b] = d[b*8 +: 8];
 end
 assign y = m;
endmodule
