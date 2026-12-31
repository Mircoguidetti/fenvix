`define SZ 3
// 32x32 output stationary array: cells as instances of a module with a parameter type, wires between them in unpacked 2D nets, zero gating of the operands with ICG per row
module icg (input logic ck, e, te, output logic g); logic l; always_latch if (!ck) l <= e | te; assign g = ck & l; endmodule
module cell_os #(parameter type A = logic signed [7:0], parameter int S = 24) (input logic ck, rn, input A wi, ni, input logic vi, ci, output A eo, so, output logic vo, co, output logic signed [S-1:0] acc);
  A x, y; logic signed [2*$bits(A)-1:0] p;
  assign p = x * y;
  always_ff @(posedge ck or negedge rn) if (!rn) begin x <= '0; y <= '0; vo <= 0; co <= 0; acc <= '0; end
  else begin vo <= vi; co <= ci; if (vi) begin x <= wi; y <= ni; end if (vo) acc <= (co ? '0 : acc) + S'(p); end
  assign eo = x, so = y;
endmodule
module b01 #(parameter int N = `ifdef SZ `SZ `else 8 `endif) (input logic clk, rst_n, te, input logic [N-1:0] ren, input logic signed [7:0] w [N], n [N], input logic [N-1:0] v, c, input logic [$clog2(N)-1:0] rs, output logic signed [N-1:0][23:0] o);
  logic signed [7:0] h [N][N+1], k [N+1][N]; logic [N:0] vv [N], cc [N]; logic signed [23:0] ac [N][N]; logic [N-1:0] g;
  for (genvar i = 0; i < N; i++) begin : r
    icg u (.ck(clk), .e(ren[i]), .te, .g(g[i]));
    assign h[i][0] = w[i], k[0][i] = n[i], vv[i][0] = v[i], cc[i][0] = c[i];
    for (genvar j = 0; j < N; j++) begin : q
      cell_os #(.A(logic signed [7:0])) p (.ck(g[i]), .rn(rst_n), .wi(h[i][j]), .ni(k[i][j]), .vi(vv[i][j]), .ci(cc[i][j]), .eo(h[i][j+1]), .so(k[i+1][j]), .vo(vv[i][j+1]), .co(cc[i][j+1]), .acc(ac[i][j]));
    end
  end
  always_ff @(posedge clk) for (int j = 0; j < N; j++) o[j] <= ac[rs][j];
endmodule
