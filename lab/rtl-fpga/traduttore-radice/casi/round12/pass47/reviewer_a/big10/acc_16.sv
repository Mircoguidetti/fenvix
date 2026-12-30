module t(input clk, rst, clr, en, input [15:0][7:0] a, b, input [3:0] r, output logic [15:0][31:0] q);
// the cells of an outer product, added up with = in one clocked process
logic [31:0] acc [16][16];
always_ff @(posedge clk) begin for (int i = 0; i < 16; i++) for (int j = 0; j < 16; j++) begin if (clr) acc[i][j] = 0; if (en) acc[i][j] = acc[i][j] + a[i] * b[j]; if (rst) acc[i][j] = 0; end
 for (int j = 0; j < 16; j++) q[j] <= acc[r][j]; end
endmodule
