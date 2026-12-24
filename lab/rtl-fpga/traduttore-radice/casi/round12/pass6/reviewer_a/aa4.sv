module t(input clk, input rst, input [3:0] be, input [2:0] s, input [31:0] d, output logic [31:0] q);
 logic [31:0] r [8]; assign q = r[s];
 for (genvar b=0;b<4;b++) always_ff @(posedge clk) if (rst) for (int i=0;i<8;i++) r[i][b*8 +: 8] <= 0; else if (be[b]) r[s][b*8 +: 8] <= d[b*8 +: 8];
endmodule
