module lzc #(parameter int unsigned WIDTH = 2, parameter bit MODE = 1'b0, parameter int unsigned CNT = WIDTH > 1 ? $clog2(WIDTH) : 1) (input logic [WIDTH-1:0] in_i, output logic [CNT-1:0] cnt_o, output logic empty_o);
  if (WIDTH == 1) begin : gd assign cnt_o[0] = !in_i[0], empty_o = !in_i[0]; end else begin : gen_lzc
    localparam int unsigned NL = $clog2(WIDTH); logic [WIDTH-1:0][NL-1:0] lut; logic [2**NL-1:0] sel; logic [2**NL-1:0][NL-1:0] ix; logic [WIDTH-1:0] tmp;
    always_comb begin : flip for (int unsigned i = 0; i < WIDTH; i++) tmp[i] = MODE ? in_i[WIDTH-1-i] : in_i[i]; end
    for (genvar j = 0; unsigned'(j) < WIDTH; j++) begin : g_l assign lut[j] = (NL)'(unsigned'(j)); end
    for (genvar level = 0; unsigned'(level) < NL; level++) begin : g_lv
      if (unsigned'(level) == NL - 1) begin : g_last for (genvar k = 0; k < 2**level; k++) begin : g_k
          if (unsigned'(k) * 2 < WIDTH - 1) begin : g_r assign sel[2**level-1+k] = tmp[k*2] | tmp[k*2+1]; assign ix[2**level-1+k] = (tmp[k*2] == 1'b1) ? lut[k*2] : lut[k*2+1]; end
          if (unsigned'(k) * 2 == WIDTH - 1) begin : g_b assign sel[2**level-1+k] = tmp[k*2]; assign ix[2**level-1+k] = lut[k*2]; end
          if (unsigned'(k) * 2 > WIDTH - 1) begin : g_o assign sel[2**level-1+k] = 1'b0; assign ix[2**level-1+k] = '0; end end end
      else begin : g_n for (genvar l = 0; l < 2**level; l++) begin : g_k assign sel[2**level-1+l] = sel[2**(level+1)-1+l*2] | sel[2**(level+1)-1+l*2+1]; assign ix[2**level-1+l] = (sel[2**(level+1)-1+l*2] == 1'b1) ? ix[2**(level+1)-1+l*2] : ix[2**(level+1)-1+l*2+1]; end end end
    assign cnt_o = NL > 0 ? ix[0] : '0, empty_o = NL > 0 ? ~sel[0] : ~(|in_i); end
endmodule
module rr_tree #(parameter int unsigned N = 5, parameter type T = logic [7:0], parameter bit Lock = 1, parameter bit Fair = 1, parameter int unsigned IW = $clog2(N), parameter type idx_t = logic [IW-1:0]) (input logic clk_i, rst_ni, flush_i, input logic [N-1:0] req_i, output logic [N-1:0] gnt_o, input T [N-1:0] data_i, output logic req_o, input logic gnt_i, output T data_o, output idx_t idx_o);
  localparam int unsigned NL = $clog2(N); idx_t [2**NL-2:0] in; T [2**NL-2:0] dn; logic [2**NL-2:0] gn, rn; idx_t rr_q, rr_d; logic [N-1:0] req_d, req_q; logic lock_d, lock_q; assign req_o = rn[0], data_o = dn[0], idx_o = in[0];
  assign lock_d = Lock & req_o & ~gnt_i, req_d = lock_q ? req_q : req_i;
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) lock_q <= '0; else if (flush_i) lock_q <= '0; else lock_q <= lock_d; always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) req_q <= '0; else if (flush_i) req_q <= '0; else req_q <= req_d;
  if (Fair) begin : f logic [N-1:0] um, lm; idx_t ui, li, nx; logic ue, le; for (genvar i = 0; i < N; i++) begin : g assign um[i] = (i > rr_q) ? req_d[i] : 1'b0, lm[i] = (i <= rr_q) ? req_d[i] : 1'b0; end
    lzc #(.WIDTH(N)) a (.in_i(um), .cnt_o(ui), .empty_o(ue)); lzc #(.WIDTH(N)) b (.in_i(lm), .cnt_o(li), .empty_o()); assign nx = ue ? li : ui, rr_d = (gnt_i && req_o) ? nx : rr_q; end
  else begin : nf assign rr_d = (gnt_i && req_o) ? ((rr_q == idx_t'(N-1)) ? '0 : rr_q + 1'b1) : rr_q; end
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) rr_q <= '0; else if (flush_i) rr_q <= '0; else rr_q <= rr_d; assign gn[0] = gnt_i;
  for (genvar level = 0; unsigned'(level) < NL; level++) begin : glv for (genvar l = 0; l < 2**level; l++) begin : gl logic sel; localparam int unsigned I0 = 2**level-1+l, I1 = 2**(level+1)-1+l*2;
    if (unsigned'(level) == NL-1) begin : first if (unsigned'(l) * 2 < N-1) begin : two assign rn[I0] = req_d[l*2] | req_d[l*2+1]; assign sel = ~req_d[l*2] | req_d[l*2+1] & rr_q[NL-1-level]; assign in[I0] = idx_t'(sel), dn[I0] = sel ? data_i[l*2+1] : data_i[l*2]; assign gnt_o[l*2] = gn[I0] & req_i[l*2] & ~sel, gnt_o[l*2+1] = gn[I0] & req_i[l*2+1] & sel; end
      if (unsigned'(l) * 2 == N-1) begin : one assign rn[I0] = req_d[l*2], in[I0] = '0, dn[I0] = data_i[l*2], gnt_o[l*2] = gn[I0] & req_i[l*2]; assign sel = 0; end if (unsigned'(l) * 2 > N-1) begin : no assign rn[I0] = 1'b0, in[I0] = idx_t'('0), dn[I0] = T'('0), sel = 0; end end
    else begin : oth assign rn[I0] = rn[I1] | rn[I1+1]; assign sel = ~rn[I1] | rn[I1+1] & rr_q[NL-1-level]; assign in[I0] = sel ? idx_t'({1'b1, in[I1+1][NL-unsigned'(level)-2:0]}) : idx_t'({1'b0, in[I1][NL-unsigned'(level)-2:0]}), dn[I0] = sel ? dn[I1+1] : dn[I1]; assign gn[I1] = gn[I0] & ~sel, gn[I1+1] = gn[I0] & sel; end end end
endmodule
module t #(parameter N = 6) (input logic clk, rst_n, fl, input logic [N-1:0] r, input logic [N-1:0][15:0] d, input logic g, output logic [N-1:0] gn, output logic v, output logic [15:0] q, output logic [2:0] ix, output logic [4:0] lc, output logic le, input logic [19:0] x);
  typedef struct packed { logic [3:0] id; logic [11:0] p; } p_t; p_t o; rr_tree #(.N(N), .T(p_t)) u (.clk_i(clk), .rst_ni(rst_n), .flush_i(fl), .req_i(r), .gnt_o(gn), .data_i(d), .req_o(v), .gnt_i(g), .data_o(o), .idx_o(ix)); assign q = o; lzc #(.WIDTH(20), .MODE(1)) z (.in_i(x), .cnt_o(lc), .empty_o(le));
endmodule
