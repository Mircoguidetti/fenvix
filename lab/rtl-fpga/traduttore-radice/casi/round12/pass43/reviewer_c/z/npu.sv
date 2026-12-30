// mini NPU: 4 authors. APB-ish cfg, command queue, 2-bank scratchpad with byte enables, 4x4 MAC grid (output stationary), requant, writeback DMA, perf counters, clock gate, irq
`define NPU_ASSERT(n, c) `ifndef SYNTHESIS n: assert property (@(posedge clk) disable iff (!rst_n) (c)) else $error(`"n`"); `endif
package npu_pkg;
  parameter int unsigned N = 4, SPAW = 6, SPDW = N*8;
  typedef enum logic [2:0] {OP_NOP, OP_LDW, OP_MAC, OP_RQ, OP_STORE, OP_CLR, OP_FENCE = 3'd7} opc_e;
  typedef struct packed { opc_e op; logic irq; logic [SPAW-1:0] src, dst; logic [5:0] len; logic [4:0] shift; logic signed [7:0] zp; } cmd_t;
  typedef struct packed { logic req, we, bank; logic [SPAW-2:0] addr; logic [SPDW-1:0] wd; logic [N-1:0] be; } sp_req_t;
  function automatic logic signed [7:0] sat(input logic signed [31:0] v); return (v > 127) ? 8'sh7f : (v < -128) ? 8'sh80 : v[7:0]; endfunction
endpackage
module npu_icg(input logic clk, en, te, output logic gclk); logic q; always_latch if (!clk) q = en | te; assign gclk = clk & q; endmodule
module npu_ram #(parameter AW=5, DW=32, parameter MASKW = DW/8) (input clk, input cs, input we, input [AW-1:0] a, input [DW-1:0] d, input [MASKW-1:0] m, output reg [DW-1:0] q);
  reg [DW-1:0] mem [(1<<AW)-1:0]; genvar g; generate for (g = 0; g < MASKW; g = g + 1) begin : by always @(posedge clk) if (cs & we & m[g]) mem[a][g*8 +: 8] <= d[g*8 +: 8]; end endgenerate always @(posedge clk) if (cs & ~we) q <= mem[a]; endmodule
module npu_fifo #(parameter type T = logic, parameter int unsigned DEPTH = 4) (input logic clk, rst_n, flush, input logic push, input T din, output logic full, input logic pop, output T dout, output logic empty, output logic [$clog2(DEPTH+1)-1:0] cnt);
  localparam int unsigned PW = (DEPTH > 1) ? $clog2(DEPTH) : 1; T [DEPTH-1:0] mem_q; logic [PW-1:0] rp, wp; assign full = cnt == DEPTH, empty = cnt == '0, dout = mem_q[rp];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin rp <= '0; wp <= '0; cnt <= '0; mem_q <= '0; end else if (flush) begin rp <= '0; wp <= '0; cnt <= '0; end else begin if (push && !full) begin mem_q[wp] <= din; wp <= (wp == PW'(DEPTH-1)) ? '0 : wp + 1'b1; end if (pop && !empty) rp <= (rp == PW'(DEPTH-1)) ? '0 : rp + 1'b1; cnt <= cnt + (push & ~full) - (pop & ~empty); end
endmodule
module npu_grid import npu_pkg::*; (input logic gclk, rst_n, clr, en, input logic [N-1:0][7:0] a, b, output logic signed [N-1:0][N-1:0][31:0] acc);
  logic signed [7:0] ar [N][N+1], br [N+1][N]; logic ev [N][N+1];
  for (genvar i = 0; i < N; i++) begin : edge_
    logic [7:0] da [i+1], db [i+1]; logic dv [i+1]; assign da[0] = a[i], db[0] = b[i], dv[0] = en; for (genvar k = 1; k <= i; k++) begin : sk always_ff @(posedge gclk) begin da[k] <= da[k-1]; db[k] <= db[k-1]; end always_ff @(posedge gclk or negedge rst_n) if (!rst_n) dv[k] <= 0; else dv[k] <= dv[k-1]; end assign ar[i][0] = da[i], br[0][i] = db[i], ev[i][0] = dv[i]; end
  for (genvar r = 0; r < N; r++) for (genvar c = 0; c < N; c++) begin : pe
    always_ff @(posedge gclk or negedge rst_n) if (!rst_n) begin ev[r][c+1] <= 1'b0; acc[r][c] <= '0; ar[r][c+1] <= '0; br[r+1][c] <= '0; end else begin ev[r][c+1] <= ev[r][c]; ar[r][c+1] <= ar[r][c]; br[r+1][c] <= br[r][c]; if (clr) acc[r][c] <= '0; else if (ev[r][c]) acc[r][c] <= $signed(acc[r][c]) + ar[r][c] * br[r][c]; end end
endmodule
module npu import npu_pkg::*; (input logic clk, rst_n, te, input logic cv, output logic cr, input cmd_t c, input sp_req_t h, output logic hgnt, hrv, output logic [SPDW-1:0] hrd, output logic irq, input logic irq_ack, output logic [31:0] perf [3], output logic idle);
  cmd_t q; logic qe, qf, pop; logic [2:0] qc; npu_fifo #(.T(cmd_t), .DEPTH(5)) u_cq (.clk, .rst_n, .flush(1'b0), .push(cv), .din(c), .full(qf), .pop, .dout(q), .empty(qe), .cnt(qc)); assign cr = ~qf;
  enum logic [2:0] {S_I, S_RD, S_RUN, S_DR, S_RQ, S_WB, S_D} s, sn; logic [5:0] n; logic [1:0] row; logic [3:0] dr; logic [N-1:0][7:0] wreg [N]; logic rdv; logic [1:0] ri;
  sp_req_t i; sp_req_t [1:0] br; logic [1:0][SPDW-1:0] brd; logic bsel, hsel; logic signed [N-1:0][N-1:0][31:0] acc; logic [N-1:0][7:0] rq;
  always_comb begin i = '0; i.bank = q.src[SPAW-1]; i.addr = q.src[SPAW-2:0] + n; i.be = '1; unique case (s) S_RD: i.req = 1'b1; S_RUN: i.req = n < q.len; S_WB: begin i.req = 1; i.we = 1; i.bank = q.dst[SPAW-1]; i.addr = q.dst[SPAW-2:0] + row; i.wd = rq; end default: ; endcase end
  assign hgnt = h.req && !(i.req && i.bank == h.bank);
  always_comb for (int b = 0; b < 2; b++) begin br[b] = '0; if (i.req && i.bank == b) br[b] = i; else if (h.req && h.bank == b) br[b] = h; end
  for (genvar b = 0; b < 2; b++) begin : bk npu_ram #(.AW(SPAW-1), .DW(SPDW)) u (.clk(clk), .cs(br[b].req), .we(br[b].we), .a(br[b].addr), .d(br[b].wd), .m(br[b].be), .q(brd[b])); end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin hrv <= 0; hsel <= 0; bsel <= 0; rdv <= 0; ri <= 0; end else begin hrv <= hgnt & ~h.we; hsel <= h.bank; bsel <= i.bank; rdv <= i.req & ~i.we; ri <= n[1:0]; end assign hrd = brd[hsel]; wire [SPDW-1:0] ird = brd[bsel];
  logic g; npu_icg u_cg (.clk, .en((s inside {S_RUN, S_DR}) || q.op == OP_CLR), .te, .gclk(g)); npu_grid u_g (.gclk(g), .rst_n, .clr(q.op == OP_CLR && s == S_D), .en(rdv && (s == S_RUN || s == S_DR)), .a(ird), .b(wreg[ri]), .acc(acc));
  always_ff @(posedge clk) if (rdv && q.op == OP_LDW) wreg[ri] <= ird;
  always_comb for (int k = 0; k < N; k++) begin automatic logic signed [31:0] t; t = acc[row][k]; if (q.shift != 0) t = (t + (32'sd1 <<< (q.shift - 1))) >>> q.shift; rq[k] = sat(t + q.zp); end
  always_comb begin sn = s; pop = 1'b0; case (s) S_I: if (!qe) case (q.op) OP_LDW: sn = S_RD; OP_MAC: sn = S_RUN; OP_RQ, OP_STORE: sn = S_WB; default: sn = S_D; endcase S_RD: if (n == N-1) sn = S_DR; S_RUN: if (n >= q.len) sn = S_DR; S_DR: if (dr == 4'd9) sn = S_D; S_WB: if (&row) sn = S_D; S_D: begin pop = 1; sn = S_I; end default: sn = S_I; endcase end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin s <= S_I; n <= '0; row <= '0; dr <= '0; irq <= '0; perf <= '{default: '0}; end else begin s <= sn; n <= (s == S_RD || s == S_RUN) ? n + 1'b1 : '0; row <= s == S_WB ? row + 1'b1 : '0; dr <= s == S_DR ? dr + 1'b1 : '0; if (pop && q.irq) irq <= 1'b1; else if (irq_ack) irq <= 1'b0; if (s != S_I) perf[0]++; if (pop) perf[1] <= perf[1] + 1; if (h.req && !hgnt) perf[2] <= perf[2] + 1; end
  assign idle = qe && s == S_I; `NPU_ASSERT(cnt_ok, qc <= 5)
endmodule
