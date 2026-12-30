// DMA with descriptors, struct unions, 2D strides, outstanding table, AXI-like interface
package dp; typedef enum logic [1:0] {RD = 2'd1, WR = 2'd2, NOP = 2'd0} op_e;
 typedef struct packed { op_e op; logic [31:0] src, dst; logic [15:0] len; logic [15:0] sstride, dstride; logic [7:0] rows; } desc_t;
 typedef union packed { desc_t d; logic [$bits(desc_t)-1:0] raw; } du_t; endpackage
interface axi #(parameter int AW = 32, DW = 128) (); logic arv, arr, rv, rr, rl, awv, awr, wv, wr, bv; logic [AW-1:0] ara, awa; logic [7:0] arl; logic [DW-1:0] rd, wd; logic [DW/8-1:0] ws; logic [3:0] arid, rid;
 modport m (output arv, ara, arl, arid, rr, awv, awa, wv, wd, ws, input arr, rv, rl, rd, rid, awr, wr, bv); endinterface
module dma import dp::*; (input logic clk, rst_n, input du_t ds, input logic dv, output logic dr, axi.m x, output logic [7:0] rows_left);
  du_t q [4]; logic [2:0] w, r; desc_t c; logic act; logic [15:0] left; logic [31:0] sa, da; logic [15:0] ob; logic [3:0] id; logic [127:0] buf_[16]; logic [4:0] bw, br;
  assign dr = !(w[2] != r[2] && w[1:0] == r[1:0]); wire empty = w == r;
  function automatic logic [15:0] m1(input logic [3:0] n, input logic f); return f ? '1 : 16'((17'd1 << n) - 1); endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin w <= 0; r <= 0; act <= 0; ob <= 0; id <= 0; left <= 0; bw <= 0; br <= 0; c <= '0; sa <= 0; da <= 0; end else begin
    if (dv && dr) begin q[w[1:0]] <= ds; w <= w + 1; end
    if (!act && !empty) begin c <= q[r[1:0]].d; r <= r + 1; act <= q[r[1:0]].d.op != NOP && q[r[1:0]].d.rows != 0; sa <= q[r[1:0]].d.src; da <= q[r[1:0]].d.dst; left <= q[r[1:0]].d.len; end
    else if (act) begin
      if (x.arv && x.arr) begin ob[id] <= 1; id <= id + 1; if (left <= 16) begin if (c.rows == 1) act <= 0; c.rows <= c.rows - 1; left <= c.len; sa <= sa + 32'(c.sstride); end else begin left <= left - 16; sa <= sa + 16; end end end
    if (x.rv && x.rr) begin buf_[bw[3:0]] <= x.rd; bw <= bw + 1; if (x.rl) ob[x.rid] <= 0; end
    if (x.wv && x.wr) begin br <= br + 1; da <= da + (c.op == WR ? 32'(c.dstride) : 32'd16); end end
  assign x.arv = act && c.op == RD && !ob[id]; assign x.ara = {sa[31:4], 4'b0}; assign x.arl = 8'((left - 1) >> 4); assign x.arid = id; assign x.rr = bw - br < 16;
  assign x.wv = bw != br; assign x.awv = x.wv; assign x.awa = da; assign x.wd = buf_[br[3:0]]; assign x.ws = m1(da[3:0], &left[3:0]); assign rows_left = c.rows;
endmodule
module b04 import dp::*; (input logic clk, rst_n, input du_t ds [2], input logic [1:0] dv, output logic [1:0] dr, input logic [1:0] arr, rv, rl, awr, wr, input logic [1:0][127:0] rd, input logic [1:0][3:0] rid, output logic [1:0][31:0] ara, awa, output logic [1:0][127:0] wd, output logic [1:0][15:0] ws, output logic [1:0] arv, wv, output logic [1:0][7:0] rl_o, output logic [1:0][7:0] arl);
  axi #(.DW(128)) b [2] ();
  for (genvar i = 0; i < 2; i++) begin assign b[i].arr = arr[i], b[i].rv = rv[i], b[i].rl = rl[i], b[i].awr = awr[i], b[i].wr = wr[i], b[i].rd = rd[i], b[i].rid = rid[i], b[i].bv = 0;
    assign ara[i] = b[i].ara, awa[i] = b[i].awa, wd[i] = b[i].wd, ws[i] = b[i].ws, arv[i] = b[i].arv, wv[i] = b[i].wv, arl[i] = b[i].arl;
    dma u (.clk, .rst_n, .ds(ds[i]), .dv(dv[i]), .dr(dr[i]), .x(b[i]), .rows_left(rl_o[i])); end
endmodule
