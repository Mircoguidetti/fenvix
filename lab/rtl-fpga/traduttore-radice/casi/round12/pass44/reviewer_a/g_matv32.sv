module matv(input clk, input wv, input [4:0] wr, input signed [31:0][7:0] wd, x, output logic signed [31:0][31:0] y);
 logic signed [7:0] w [32][32]; always_ff @(posedge clk) if (wv) for (int j=0;j<32;j++) w[wr][j] <= wd[j];
 always_ff @(posedge clk) for (int i=0;i<32;i++) begin automatic logic signed [31:0] s = 0; for (int j=0;j<32;j++) s += w[i][j]*$signed(x[j]); y[i] <= s; end endmodule
