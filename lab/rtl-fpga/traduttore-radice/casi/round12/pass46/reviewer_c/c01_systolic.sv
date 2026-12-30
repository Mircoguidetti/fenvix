package npu_pkg;
  parameter int DW = 8; parameter int AW = 32;
  typedef enum logic [1:0] {WS, OS, BYP, IDLE} mode_e;
  typedef struct packed { logic valid; logic last; mode_e mode; logic signed [DW-1:0] a; } west_t;
  typedef struct packed { logic valid; logic sel; logic signed [AW-1:0] p; } north_t;
  function automatic logic signed [AW-1:0] sat_add(input logic signed [AW-1:0] x, y);
    logic signed [AW:0] s; s = (AW+1)'(x) + (AW+1)'(y);
    if (s[AW] != s[AW-1]) return s[AW] ? {1'b1, {(AW-1){1'b0}}} : {1'b0, {(AW-1){1'b1}}};
    return s[AW-1:0];
  endfunction
endpackage
module pe import npu_pkg::*; (input logic clk, rst_n, ld, input west_t w_i, input north_t n_i, output west_t e_o, output north_t s_o);
  logic signed [DW-1:0] wgt [2]; logic signed [2*DW-1:0] prod; logic signed [AW-1:0] acc;
  assign prod = w_i.a * wgt[n_i.sel];
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin wgt[0] <= '0; wgt[1] <= '0; acc <= '0; e_o <= '0; s_o <= '0; end
    else begin
      if (ld) wgt[~n_i.sel] <= n_i.p[DW-1:0];
      e_o <= w_i; s_o.valid <= n_i.valid; s_o.sel <= n_i.sel;
      unique case (w_i.mode)
        WS: if (w_i.valid) s_o.p <= sat_add(n_i.p, AW'(prod)); else s_o.p <= n_i.p;
        OS: begin if (w_i.valid) acc <= w_i.last ? AW'(prod) : sat_add(acc, AW'(prod)); s_o.p <= w_i.last ? acc : n_i.p; end
        BYP: s_o.p <= n_i.p;
        default: s_o.p <= s_o.p;
      endcase
    end
endmodule
module c01 import npu_pkg::*; #(parameter R = 16, C = 16) (input logic clk, rst_n, input logic [C-1:0] ld, input west_t [R-1:0] west, input north_t [C-1:0] north, output north_t [C-1:0] south, output logic [R-1:0] ev);
  west_t w [R][C+1]; north_t n [R+1][C];
  for (genvar r = 0; r < R; r++) begin : g_r
    assign w[r][0] = west[r]; assign ev[r] = w[r][C].valid;
    for (genvar c = 0; c < C; c++) begin : g_c
      pe u_pe (.clk, .rst_n, .ld(ld[c]), .w_i(w[r][c]), .n_i(n[r][c]), .e_o(w[r][c+1]), .s_o(n[r+1][c]));
    end
  end
  for (genvar c = 0; c < C; c++) begin : g_io assign n[0][c] = north[c]; assign south[c] = n[R][c]; end
endmodule
