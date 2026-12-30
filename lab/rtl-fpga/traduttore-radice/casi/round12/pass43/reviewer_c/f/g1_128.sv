// 64x64 PE grid, all in one always_ff with structures (behavioural style)
module grid #(parameter int R = 128, C = 128) (input logic clk, rst, input logic [1:0] mode, input logic [R-1:0][7:0] a, input logic [C-1:0][7:0] w, input logic [R-1:0] av, output logic signed [C-1:0][31:0] o);
 typedef struct packed { logic v; logic signed [7:0] a; logic signed [7:0] w; logic signed [31:0] acc; } pe_t;
 pe_t pe [R][C];
 always_ff @(posedge clk) begin
  for (int r = 0; r < R; r++) for (int c = 0; c < C; c++) begin
    automatic pe_t left; automatic logic signed [31:0] up;
    if (c == 0) begin left = '0; left.v = av[r]; left.a = a[r]; end else left = pe[r][c-1];
    if (r == 0) up = 0; else up = pe[r-1][c].acc;
    pe[r][c].v <= left.v;
    case (mode)
      2'd0: begin if (left.v) begin pe[r][c].a <= left.a; pe[r][c].acc <= up + left.a * pe[r][c].w; end end
      2'd1: pe[r][c].w <= (r == 0) ? w[c] : pe[r-1][c].w;
      2'd2: pe[r][c].acc <= (c == 0) ? '0 : pe[r][c-1].acc;
      default: if (pe[r][c].acc[31]) pe[r][c].acc <= '0;
    endcase
    if (rst) pe[r][c] <= '0;
  end
 end
 always_comb for (int c = 0; c < C; c++) o[c] = pe[R-1][c].acc;
endmodule
