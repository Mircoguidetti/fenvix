module t(input clk, rst, en, input [47:0][7:0] a, input [7:0] r, c, output logic signed [31:0] y);
 typedef struct packed {logic v; logic [7:0] h; logic [31:0] s;} pe_t; pe_t [47:0][47:0] p;
 always_ff @(posedge clk) for (int i = 0; i < 48; i++) for (int j = 0; j < 48; j++)
  if (rst) begin p[i][j].v <= 0; p[i][j].h <= 0; p[i][j].s <= 0; end
  else if (en) begin p[i][j].v <= 1; p[i][j].h <= j == 0 ? a[i] : p[i][j == 0 ? 0 : j-1].h; p[i][j].s <= p[i][j].s + 32'(p[i][j].h); end
 assign y = p[r][c].v ? p[r][c].s : 0; endmodule
