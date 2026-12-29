// DMA with linked descriptors, 2D strides, 4K boundary split, outstanding counter
interface axi_if #(parameter AW=16, DW=32) (input logic clk); logic arv, arr, rv, rr, rl; logic [AW-1:0] ara; logic [3:0] arl; logic [DW-1:0] rd;
 modport m (input clk, arr, rv, rd, rl, output arv, ara, arl, rr); modport s (input arv, ara, arl, rr, output arr, rv, rd, rl); endinterface
package dma_pkg; typedef struct packed { logic last; logic irq; logic [5:0] rows; logic [15:0] src; logic [15:0] dst; logic [11:0] len; logic [11:0] stride; } desc_t; endpackage
module dma_core import dma_pkg::*; (axi_if.m ax, input logic rst_n, input logic push, input desc_t d, output logic full, output logic wv, output logic [15:0] wa, output logic [31:0] wd, output logic irq, output logic [3:0] outst, output logic busy);
  desc_t q[2]; logic [1:0] vld; logic hp, tp; desc_t c; typedef enum logic [1:0] {S_IDLE, S_ROW, S_ISSUE, S_WAIT} st_t; st_t st, nx; logic [15:0] sa, da; logic [11:0] left; logic [5:0] row; logic [15:0] rowsa;
  logic [12:0] to4k; logic [6:0] beats; wire ish = ax.arv && ax.arr; wire rsh = ax.rv && ax.rr;
  assign full = &vld; assign to4k = 13'h1000 - sa[11:0]; assign beats = (left[11:2] > 16 ? 16 : left[11:2]); wire [6:0] bb = to4k[12:2] < beats ? to4k[8:2] : beats;
  assign ax.arv = st == S_ISSUE && outst < 4'd8 && left != 0; assign ax.ara = sa; assign ax.arl = 4'(bb - 1); assign ax.rr = 1'b1; assign busy = st != S_IDLE;
  always_comb begin nx = st; case (st) S_IDLE: if (|vld) nx = S_ROW; S_ROW: nx = c.len[11:2] == 0 ? S_WAIT : S_ISSUE; S_ISSUE: if (left == 0) nx = row == c.rows ? S_WAIT : S_ROW; S_WAIT: if (outst == 0) nx = S_IDLE; endcase end
  always_ff @(posedge ax.clk or negedge rst_n) if (!rst_n) begin st <= S_IDLE; vld <= 0; hp <= 0; tp <= 0; outst <= 0; irq <= 0; wv <= 0; c <= '0; sa <= 0; da <= 0; left <= 0; row <= 0; rowsa <= 0; wa <= 0; wd <= 0; end
   else begin st <= nx; irq <= 1'b0; wv <= rsh; if (rsh) begin wa <= da; wd <= {<<8{ax.rd}}; da <= da + 4; end
     if (push && !full) begin q[tp] <= d; vld[tp] <= 1; tp <= ~tp; end
     case (st) S_IDLE: if (vld[hp]) begin c <= q[hp]; vld[hp] <= 1'b0; hp <= ~hp; rowsa <= q[hp].src; da <= q[hp].dst; row <= 0; end
      S_ROW: begin sa <= rowsa; rowsa <= rowsa + c.stride; left <= {c.len[11:2],2'b0}; row <= row + 1; end
      S_ISSUE: if (ish) begin sa <= sa + {bb,2'b0}; left <= left - {bb,2'b0}; end
      S_WAIT: if (outst==0) irq <= c.irq; default:; endcase
     case ({ish, rsh && ax.rl}) 2'b10: outst <= outst + 1; 2'b01: outst <= outst - 1; default:; endcase end
endmodule
module b03 import dma_pkg::*; (input logic clk, rst_n, push, input desc_t d, output logic full, wv, output logic [15:0] wa, output logic [31:0] wd, output logic irq, busy, output logic [3:0] outst, input logic arr, rv, rl, input logic [31:0] rd, output logic arv, output logic [15:0] ara, output logic [3:0] arl);
  axi_if ax(clk); assign ax.arr = arr; assign ax.rv = rv; assign ax.rl = rl; assign ax.rd = rd; assign arv = ax.arv; assign ara = ax.ara; assign arl = ax.arl;
  dma_core u (.ax(ax), .*);
endmodule
