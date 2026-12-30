module rob #(parameter N = 128, TAGW = 7, DW = 64, WB = 8, RET = 8) (
  input clk, input rst_n, input flush,
  input alloc_v, output alloc_r, output [TAGW-1:0] alloc_tag, input [5:0] alloc_rd,
  input [WB-1:0] wb_v, input [WB*TAGW-1:0] wb_tag, input [WB*DW-1:0] wb_d, input [WB-1:0] wb_exc,
  output logic [RET-1:0] ret_v, output logic [RET-1:0][5:0] ret_rd, output logic [RET-1:0][DW-1:0] ret_d, output logic exc);
  typedef struct packed { logic busy, done, exc; logic [5:0] rd; logic [DW-1:0] data; } entry_t;
  entry_t [N-1:0] e_q, e_d;
  reg [TAGW:0] cnt; reg [TAGW-1:0] hd, tl;
  assign alloc_r = cnt < N; assign alloc_tag = tl;
  logic [3:0] nret;
  always_comb begin
    e_d = e_q; nret = 0; ret_v = '0; ret_rd = 'x; ret_d = '0; exc = 0;
    for (int w = 0; w < WB; w++)
      if (wb_v[w] && e_q[wb_tag[w*TAGW +: TAGW]].busy) begin
        e_d[wb_tag[w*TAGW +: TAGW]].done = 1'b1;
        e_d[wb_tag[w*TAGW +: TAGW]].data = wb_d[w*DW +: DW];
        e_d[wb_tag[w*TAGW +: TAGW]].exc |= wb_exc[w];
      end
    for (int r = 0; r < RET; r++) begin
      logic [TAGW-1:0] ix;
      ix = hd + r;
      ret_rd[r] = e_q[ix].rd; ret_d[r] = e_q[ix].data;
      if (!(e_q[ix].busy && e_q[ix].done)) break;
      if (e_q[ix].exc) begin exc = (r == 0); break; end
      ret_v[r] = 1'b1; nret++; e_d[ix].busy = 1'b0;
    end
    if (alloc_v && alloc_r) e_d[tl] = '{busy: 1'b1, rd: alloc_rd, default: '0};
    if (flush | exc) for (int i = 0; i < N; i++) e_d[i].busy = 1'b0;
  end
  always_ff @(posedge clk, negedge rst_n)
    if (~rst_n) begin e_q <= '0; cnt <= '0; hd <= '0; tl <= '0; end
    else begin
      e_q <= e_d;
      if (flush | exc) begin cnt <= 0; hd <= 0; tl <= 0; end
      else begin cnt <= cnt + (alloc_v & alloc_r) - nret; hd <= hd + nret; tl <= tl + (alloc_v & alloc_r); end
    end
endmodule
