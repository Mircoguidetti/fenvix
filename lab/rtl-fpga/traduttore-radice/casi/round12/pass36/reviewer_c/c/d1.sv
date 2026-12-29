// OpenTitan/regtool style + PeakRDL style
package reg_pkg;
  typedef enum logic [2:0] { SwAccessRW = 3'd0, SwAccessRO, SwAccessWO, SwAccessW1C, SwAccessW1S, SwAccessW0C, SwAccessRC } sw_access_e;
  typedef struct packed { struct packed { logic q; logic qe; } en; struct packed { logic [15:0] q; } base; } ctrl_reg_t;
  typedef struct packed { ctrl_reg_t [3:0] ch; struct packed { logic [7:0] q; logic qe; } intr; } reg2hw_t;
  typedef struct packed { struct packed { logic [7:0] d; logic de; } intr; struct packed { logic [31:0] d; } perf; } hw2reg_t;
  parameter logic [5:0] CTRL_OFF [4] = '{6'h0, 6'h4, 6'h8, 6'hc};
  parameter logic [5:0] INTR_OFF = 6'h10, PERF_OFF = 6'h14, SCR_OFF = 6'h18;
  parameter logic [3:0] PERMIT [7] = '{4'b0111,4'b0111,4'b0111,4'b0111,4'b0001,4'b1111,4'b1111};
endpackage
module prim_subreg_arb import reg_pkg::*; #(parameter int DW = 32, parameter sw_access_e SwAccess = SwAccessRW)(input we, input [DW-1:0] wd, input de, input [DW-1:0] d, input [DW-1:0] q, output logic wr_en, output logic [DW-1:0] wr_data);
  if (SwAccess inside {SwAccessRW, SwAccessWO}) begin : gen_w
    assign wr_en = we | de; assign wr_data = (we == 1'b1) ? wd : d; logic [DW-1:0] unused_q_wo; assign unused_q_wo = q;
  end else if (SwAccess == SwAccessRO) begin : gen_ro
    assign wr_en = de; assign wr_data = d;
  end else if (SwAccess == SwAccessW1S) begin : gen_w1s
    assign wr_en = we | de; assign wr_data = (de ? d : q) | (we ? wd : '0);
  end else if (SwAccess == SwAccessW1C) begin : gen_w1c
    assign wr_en = we | de; assign wr_data = (de ? d : q) & (we ? ~wd : '1);
  end else begin : gen_x assign wr_en = de; assign wr_data = d; end
endmodule
module prim_subreg import reg_pkg::*; #(parameter int DW = 32, parameter sw_access_e SwAccess = SwAccessRW, parameter logic [DW-1:0] RESVAL = '0, parameter bit Mubi = 1'b0)(input clk_i, input rst_ni, input we, input [DW-1:0] wd, input de, input [DW-1:0] d, output logic qe, output logic [DW-1:0] q, output logic [DW-1:0] ds, output logic [DW-1:0] qs);
  logic wr_en; logic [DW-1:0] wr_data;
  prim_subreg_arb #(.DW(DW), .SwAccess(SwAccess)) wr_en_data_arb(.we, .wd, .de, .d, .q, .wr_en, .wr_data);
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) q <= RESVAL; else if (wr_en) q <= wr_data;
  always_ff @(posedge clk_i or negedge rst_ni) if (!rst_ni) qe <= 1'b0; else qe <= we;
  assign ds = wr_en ? wr_data : qs; assign qs = q;
endmodule
module d1 import reg_pkg::*; (input clk_i, input rst_ni, input logic req, we, input logic [5:0] addr, input logic [31:0] wdata, input logic [3:0] be, output logic [31:0] rdata, output logic err, output reg2hw_t reg2hw, input hw2reg_t hw2reg, output logic intr_o);
  logic [6:0] hit; logic wr_err, miss; logic reg_we, reg_re; logic [31:0] scr_qs, perf_qs; logic [7:0] intr_qs; logic [3:0][31:0] ch_qs; logic [31:0] rnext;
  assign reg_we = req & we & ~err; assign reg_re = req & ~we & ~err;
  always_comb begin hit = '0;
    for (int i = 0; i < 4; i++) hit[i] = addr == CTRL_OFF[i];
    hit[4] = addr == INTR_OFF; hit[5] = (addr == PERF_OFF); hit[6] = addr == SCR_OFF; end
  assign miss = req ? ~|hit : 1'b0;
  always_comb begin wr_err = 0; foreach (PERMIT[i]) wr_err |= hit[i] & |(PERMIT[i] & ~be); wr_err &= we & req; end
  assign err = miss | wr_err;
  for (genvar i = 0; i < 4; i++) begin : g_ch
    logic f; assign ch_qs[i][31:17] = '0;
    prim_subreg #(.DW(1), .RESVAL(1'(i == 2))) u_en(.clk_i, .rst_ni, .we(hit[i] & reg_we), .wd(wdata[0]), .de(1'b0), .d('0), .qe(reg2hw.ch[i].en.qe), .q(reg2hw.ch[i].en.q), .ds(), .qs(ch_qs[i][0]));
    prim_subreg #(.DW(16), .RESVAL(16'(i * 'h1111))) u_base(.clk_i, .rst_ni, .we(hit[i] & reg_we), .wd(wdata[16:1]), .de(1'b0), .d('0), .qe(), .q(reg2hw.ch[i].base.q), .ds(), .qs(ch_qs[i][16:1]));
  end
  prim_subreg #(.DW(8), .SwAccess(SwAccessW1C)) u_i(.clk_i, .rst_ni, .we(hit[4] & reg_we), .wd(wdata[7:0]), .de(hw2reg.intr.de), .d(hw2reg.intr.d), .qe(reg2hw.intr.qe), .q(reg2hw.intr.q), .ds(), .qs(intr_qs));
  prim_subreg #(.DW(32), .SwAccess(SwAccessRO)) u_p(.clk_i, .rst_ni, .we(1'b0), .wd('0), .de(1'b1), .d(hw2reg.perf.d), .qe(), .q(), .ds(), .qs(perf_qs));
  for (genvar b = 0; b < 4; b++) prim_subreg #(.DW(8), .SwAccess(SwAccessW1S), .RESVAL(8'hA5 ^ 8'(b))) u_s(.clk_i, .rst_ni, .we(hit[6] & reg_we), .wd(wdata[b*8+:8]), .de('0), .d('0), .qe(), .q(), .ds(), .qs(scr_qs[b*8+:8]));
  always_comb begin rnext = '0;
    unique case (1'b1)
      hit[0], hit[1], hit[2], hit[3]: for (int i = 0; i < 4; i++) if (hit[i]) rnext |= ch_qs[i];
      hit[4]: rnext[7:0] = intr_qs; hit[5]: rnext = perf_qs; hit[6]: rnext = scr_qs;
      default: rnext = '1;
    endcase end
  assign rdata = reg_re ? rnext : 32'hffff_ffff; assign intr_o = |reg2hw.intr.q;
endmodule
