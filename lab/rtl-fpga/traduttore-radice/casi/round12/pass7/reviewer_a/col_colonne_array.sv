module t(input clk, input [1:0] i, input [3:0] we, input [31:0] d, output [127:0] y);
 logic [31:0] m [4];
 for (genvar b=0; b<4; b++) always_comb begin
  for (int r=0; r<4; r++) m[r][b*8 +: 8] = 8'h00;
  if (we[b]) m[i][b*8 +: 8] = d[b*8 +: 8];
 end
 assign y = {m[3],m[2],m[1],m[0]};
endmodule
