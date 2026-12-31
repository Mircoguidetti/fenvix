module t(input clk, input [1:0] r, input [2:0] c, input we, input d, output logic [3:0][5:0][7:0] m, output logic y);
 always_ff @(posedge clk) if (we && c < 6) m[r][c][0] <= d;
 assign y = c < 6 ? m[r][c][7] : 1'b0;
endmodule
