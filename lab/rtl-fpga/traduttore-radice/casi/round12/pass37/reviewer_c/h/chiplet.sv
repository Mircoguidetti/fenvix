`define FF(q, d, rv) always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) q <= rv; else q <= d;
package tpu_pkg;
  parameter int unsigned Rows = 4, Cols = 4, DataW = 8, AccW = 32, SpadAw = 4;
  typedef logic signed [DataW-1:0] act_t; typedef logic signed [AccW-1:0] acc_t;
  typedef enum logic [2:0] {ISA_NOP, ISA_LDW, ISA_EXEC, ISA_STORE, ISA_CFG} opc_e;
  typedef struct packed {opc_e opc; logic [SpadAw-1:0] src, dst; logic [3:0] len; union packed {logic [7:0] raw; struct packed {logic relu; logic [1:0] rsvd; logic [4:0] shift;} cfg;} u;} instr_t;
  function automatic act_t requant(acc_t a, logic [4:0] sh, logic relu); acc_t r; r = a >>> sh; if (sh != 0 && a[sh-1]) r = r + 1; if (relu && r < 0) r = '0; if (r > acc_t'(127)) return 8'sd127; else if (r < -acc_t'(128)) return -8'sd128; return act_t'(r); endfunction
endpackage
module mac_cell import tpu_pkg::*; (input logic clk_i, rst_ni, input logic load_i, en_i, clr_i, input act_t a_i, input act_t w_i, input acc_t s_i, output act_t a_o, output acc_t s_o);
  act_t w_q; acc_t s_q; act_t a_q;
  always_ff @(posedge clk_i) if (load_i) w_q <= w_i;
  `FF(a_q, en_i ? a_i : a_q, '0)
  `FF(s_q, clr_i ? '0 : en_i ? s_i + acc_t'(a_i * w_q) : s_q, '0)
  assign a_o = a_q; assign s_o = s_q;
endmodule
module mac_arr import tpu_pkg::*; (input logic clk_i, rst_ni, load_i, en_i, clr_i, input logic [$clog2(Rows)-1:0] lrow_i, input act_t [Cols-1:0] w_i, input act_t [Rows-1:0] a_i, output acc_t [Cols-1:0] s_o);
  act_t [Rows-1:0][Cols:0] a; acc_t [Rows:0][Cols-1:0] s; assign s[0] = '0; assign s_o = s[Rows];
  for (genvar r = 0; r < Rows; r++) begin : gen_r assign a[r][0] = a_i[r]; for (genvar c = 0; c < Cols; c++) begin : gen_c
    mac_cell i_mac (.clk_i, .rst_ni, .load_i(load_i && lrow_i == r), .en_i, .clr_i, .a_i(a[r][c]), .w_i(w_i[c]), .s_i(s[r][c]), .a_o(a[r][c+1]), .s_o(s[r+1][c])); end end
endmodule
module skew import tpu_pkg::*; #(parameter int unsigned N = 4) (input logic clk_i, rst_ni, en_i, input act_t [N-1:0] d_i, output act_t [N-1:0] q_o);
  for (genvar i=0;i<N;i++) begin : g if (i==0) begin : z assign q_o[0]=d_i[0]; end else begin : nz act_t [i-1:0] sr; always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) sr <= '0; else if (en_i) sr <= (i*DataW)'({sr, d_i[i]}); assign q_o[i] = sr[i-1]; end end
endmodule
module spad import tpu_pkg::*; #(parameter int unsigned W=32) (input logic clk_i, req_i, we_i, input logic [SpadAw-1:0] addr_i, input logic [W-1:0] wdata_i, input logic [W/8-1:0] be_i, output logic [W-1:0] rdata_o);
  logic [W-1:0] mem [2**SpadAw]; logic [W-1:0] bm; always_comb for (int i=0;i<W;i++) bm[i]=be_i[i/8];
  always_ff @(posedge clk_i) if (req_i) begin if (we_i) mem[addr_i] <= (wdata_i & bm) | (mem[addr_i] & ~bm); else rdata_o <= mem[addr_i]; end
endmodule
module tile import tpu_pkg::*; (input logic clk_i, rst_ni, input logic iv_i, output logic ir_o, input logic [$bits(instr_t)-1:0] instr_i, input logic hv_i, hwe_i, input logic [SpadAw-1:0] ha_i, input logic [31:0] hd_i, input logic [3:0] hbe_i, output logic [31:0] hq_o, output logic busy_o, output logic [15:0] perf_o);
  instr_t in, cur; typedef enum logic [2:0] {IDLE, RD, RUN, FLUSH, WB} st_e; st_e st_q, st_d; logic [3:0] cnt_q, cnt_d; logic [4:0] sh_q; logic relu_q; logic rdv_q, wq; logic [3:0] rdr_q;
  logic req, we; logic [SpadAw-1:0] addr; logic [31:0] wd, rd; act_t [3:0] ska, res; acc_t [3:0] s; logic load, run, clr;
  assign in = instr_t'(instr_i); assign ir_o = st_q == IDLE; assign busy_o = ~ir_o; assign hq_o = rd;
  always_comb begin
    st_d = st_q; cnt_d = cnt_q; req = 1'b0; we = 1'b0; addr = cur.src + cnt_q; wd = res; clr = 1'b0;
    unique case (st_q)
      IDLE: if (iv_i) begin cnt_d = '0; unique case (in.opc) ISA_LDW, ISA_EXEC: st_d = RD; ISA_STORE: st_d = WB; default: ; endcase clr = in.opc == ISA_EXEC; end
      RD: begin req = 1'b1; cnt_d = cnt_q + 1; if (cnt_q == cur.len) begin st_d = cur.opc == ISA_EXEC ? FLUSH : IDLE; cnt_d = '0; end end
      FLUSH: begin cnt_d = cnt_q + 1; if (cnt_q == 4'(Rows+Cols-1)) st_d = IDLE; end
      WB: begin req = 1'b1; we = 1'b1; addr = cur.dst; st_d = IDLE; end
      default: st_d = IDLE;
    endcase
    if (st_q == IDLE && hv_i) begin req = 1'b1; we = hwe_i; addr = ha_i; wd = hd_i; end
  end
  `FF(st_q, st_d, IDLE) `FF(cnt_q, cnt_d, '0)
  `FF(rdv_q, st_q == RD, 1'b0) `FF(rdr_q, cnt_q, '0)
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) begin cur <= '0; {sh_q, relu_q} <= '0; perf_o <= '0; end else begin if (iv_i && ir_o) begin cur <= in; if (in.opc == ISA_CFG) begin sh_q <= in.u.cfg.shift; relu_q <= in.u.cfg.relu; end end if (busy_o) perf_o <= &perf_o ? perf_o : perf_o + 1; end
  assign load = rdv_q && cur.opc == ISA_LDW; assign run = (rdv_q && cur.opc == ISA_EXEC) || st_q == FLUSH;
  spad #(32) i_sp (.clk_i, .req_i(req), .we_i(we), .addr_i(addr), .wdata_i(wd), .be_i(st_q == WB ? '1 : hbe_i), .rdata_o(rd));
  skew i_sk (.clk_i, .rst_ni, .en_i(run), .d_i(st_q == FLUSH ? '0 : rd), .q_o(ska));
  mac_arr i_arr (.clk_i, .rst_ni, .load_i(load), .en_i(run), .clr_i(clr), .lrow_i(rdr_q[1:0]), .w_i(rd), .a_i(ska), .s_o(s));
  always_comb foreach (res[i]) res[i] = requant(s[i], sh_q, relu_q);
endmodule
module icgx(input logic clk, en, te, output logic gclk); logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module rst_sync(input logic clk, rst_n, scan_mode, output logic rst_o); logic [1:0] s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else s <= {s[0],1'b1}; assign rst_o = scan_mode ? rst_n : s[1]; endmodule
module afifo #(parameter int W=8, A=2) (input logic wclk, wrst_n, winc, input logic [W-1:0] wdata, output logic wfull, input logic rclk, rrst_n, rinc, output logic [W-1:0] rdata, output logic rempty);
  logic [W-1:0] mem [1<<A]; logic [A:0] wbin, rbin, wg, rg; (* ASYNC_REG="TRUE" *) logic [A:0] w1, w2, r1, r2;
  wire [A:0] wbn = wbin + (winc & ~wfull); wire [A:0] rbn = rbin + (rinc & ~rempty);
  wire [A:0] wgn = (wbn>>1)^wbn; wire [A:0] rgn = (rbn>>1)^rbn;
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wbin<='0; wg<='0; w1<='0; w2<='0; wfull<=0; end else begin wbin<=wbn; wg<=wgn; {w2,w1}<={w1,rg}; wfull <= wgn == {~w2[A:A-1], w2[A-2:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rbin<='0; rg<='0; r1<='0; r2<='0; rempty<=1; end else begin rbin<=rbn; rg<=rgn; {r2,r1}<={r1,wg}; rempty <= rgn == r2; end
  always_ff @(posedge wclk) if (winc & ~wfull) mem[wbin[A-1:0]] <= wdata;
  assign rdata = mem[rbin[A-1:0]];
endmodule
module chiplet(input logic clk_a, clk_b, rst_n, te, input logic iv, input logic [27:0] ins, input logic hv, hwe, input logic [3:0] ha, input logic [31:0] hd, input logic [1:0] slp, output logic [31:0] q0, q1, output logic [1:0] bz, output logic [15:0] p0, p1, output logic full);
 logic ra, rb; rst_sync sa(.clk(clk_a), .rst_n, .scan_mode(te), .rst_o(ra)); rst_sync sb(.clk(clk_b), .rst_n, .scan_mode(te), .rst_o(rb)); logic ga, gb; icgx ca(.clk(clk_a), .en(~slp[0]), .te, .gclk(ga)); logic [31:0] ho; logic e, pop, ir; icgx cb(.clk(clk_b), .en(~slp[1] | ~e | bz[1]), .te, .gclk(gb));
 tile t0(.clk_i(ga), .rst_ni(ra), .iv_i(iv), .ir_o(), .instr_i(ins), .hv_i(hv), .hwe_i(hwe), .ha_i(ha), .hd_i(hd), .hbe_i('1), .hq_o(q0), .busy_o(bz[0]), .perf_o(p0));
 afifo #(.W(32), .A(2)) f(.wclk(ga), .wrst_n(ra), .winc(hv & ~hwe), .wdata({q0[27:0], ha}), .wfull(full), .rclk(gb), .rrst_n(rb), .rinc(pop), .rdata(ho), .rempty(e)); assign pop = ~e & ir;
 tile t1(.clk_i(gb), .rst_ni(rb), .iv_i(~e), .ir_o(ir), .instr_i(ho[31:4]), .hv_i(pop), .hwe_i(1'b1), .ha_i(ho[3:0]), .hd_i(ho), .hbe_i(4'(ho[7:4])), .hq_o(q1), .busy_o(bz[1]), .perf_o(p1)); endmodule
