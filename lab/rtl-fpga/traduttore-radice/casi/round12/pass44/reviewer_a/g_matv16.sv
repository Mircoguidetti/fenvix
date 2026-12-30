module matv(input clk, input wv, input [3:0] wr, input signed [15:0][7:0] wd, x, output logic signed [15:0][31:0] y);
 logic signed [7:0] w [16][16]; always_ff @(posedge clk) if (wv) for (int j=0;j<16;j++) w[wr][j] <= wd[j];
 always_ff @(posedge clk) for (int i=0;i<16;i++) begin automatic logic signed [31:0] s = 0; for (int j=0;j<16;j++) s += w[i][j]*$signed(x[j]); y[i] <= s; end endmodule
