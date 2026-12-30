module matv(input clk, input wv, input [2:0] wr, input signed [7:0][7:0] wd, x, output logic signed [7:0][31:0] y);
 logic signed [7:0] w [8][8]; always_ff @(posedge clk) if (wv) for (int j=0;j<8;j++) w[wr][j] <= wd[j];
 always_ff @(posedge clk) for (int i=0;i<8;i++) begin automatic logic signed [31:0] s = 0; for (int j=0;j<8;j++) s += w[i][j]*$signed(x[j]); y[i] <= s; end endmodule
