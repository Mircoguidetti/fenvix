// issue queue with table of unpacked struct array, age matrix, wakeup, 2 issue ports
module iq #(parameter int N = 8, PW = 6, NW = 3, NI = 2) (
  input logic clk_i, rst_ni, flush_i,
  input logic disp_v_i, output logic disp_r_o, input logic [PW-1:0] s1_i, s2_i, d_i, input logic s1r_i, s2r_i, input logic [3:0] op_i,
  input logic [NW-1:0] wk_v_i, input logic [NW-1:0][PW-1:0] wk_t_i,
  output logic [NI-1:0] is_v_o, output logic [NI-1:0][PW-1:0] is_d_o, is_s1_o, output logic [NI-1:0][3:0] is_op_o, input logic [NI-1:0] is_r_i);
  typedef struct packed { logic [PW-1:0] tag; logic rdy; } src_t;
  typedef struct packed { logic v; logic [3:0] op; logic [PW-1:0] d; src_t [1:0] s; } ent_t;
  ent_t tab_q [N], tab_d [N];
  logic [N-1:0][N-1:0] age_q, age_d;   // age[i][j] i older than j
  logic [N-1:0] free, rdy, rem; logic [NI-1:0][N-1:0] sel;
  always_comb foreach (tab_q[i]) begin free[i] = ~tab_q[i].v; rdy[i] = tab_q[i].v & tab_q[i].s[0].rdy & tab_q[i].s[1].rdy & (tab_q[i].op != 4'hf); end
  assign disp_r_o = |free;
  wire [N-1:0] al = free & -free;
  always_comb begin
    rem = rdy; is_v_o = '0; is_d_o = '0; is_s1_o = '0; is_op_o = '0; sel = '0;
    for (int p = 0; p < NI; p++) begin
      for (int i = 0; i < N; i++) sel[p][i] = rem[i] & ~|(rem & {age_q[7][i], age_q[6][i], age_q[5][i], age_q[4][i], age_q[3][i], age_q[2][i], age_q[1][i], age_q[0][i]});
      rem &= ~sel[p];
      is_v_o[p] = |sel[p];
      for (int i = 0; i < N; i++) if (sel[p][i]) begin is_d_o[p] |= tab_q[i].d; is_s1_o[p] |= tab_q[i].s[0].tag; is_op_o[p] |= tab_q[i].op; end
    end
  end
  // verilator lint_off UNOPTFLAT
  function automatic logic hit(input logic [PW-1:0] t); /*verilator no_inline_task*/ hit = 1'b0; for (int w = 0; w < NW; w++) hit |= wk_v_i[w] && wk_t_i[w] == t; endfunction
  always_comb begin
    tab_d = tab_q; age_d = age_q;
    foreach (tab_d[i]) begin
      for (int k = 0; k < 2; k++) if (hit(tab_q[i].s[k].tag)) tab_d[i].s[k].rdy = 1'b1;
      for (int p = 0; p < NI; p++) if (sel[p][i] && is_r_i[p]) tab_d[i].v = 1'b0;
      if (disp_v_i && al[i]) begin
        tab_d[i].v = 1'b1; tab_d[i].op = op_i; tab_d[i].d = d_i;
        tab_d[i].s[0] = '{tag: s1_i, rdy: s1r_i | hit(s1_i)}; tab_d[i].s[1] = '{s2_i, s2r_i | hit(s2_i)};
        age_d[i] = '0; for (int j = 0; j < N; j++) age_d[j][i] = j != i;
      end
      if (flush_i) tab_d[i].v = 1'b0;
    end
  end
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) begin foreach (tab_q[i]) tab_q[i] <= '0; age_q <= '0; end else begin tab_q <= tab_d; age_q <= age_d; end
endmodule
