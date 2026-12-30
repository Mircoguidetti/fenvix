module t(input clk, rst, clr, en, input [7:0][7:0] a, b, input [2:0] r, output logic [7:0][31:0] q);
// the cells of an outer product, added up with = in one clocked process
logic [31:0] acc [8][8];
always_ff @(posedge clk) begin for (int i = 0; i < 8; i++) for (int j = 0; j < 8; j++) begin if (clr) acc[i][j] = 0; if (en) acc[i][j] = acc[i][j] + a[i] * b[j]; if (rst) acc[i][j] = 0; end
 for (int j = 0; j < 8; j++) q[j] <= acc[r][j]; end
endmodule
