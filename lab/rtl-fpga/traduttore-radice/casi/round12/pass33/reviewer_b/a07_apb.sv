package rp; localparam int NR = 6; typedef enum bit [2:0] {CTRL, STAT, TIMLO, TIMHI, CMP, SCR} reg_e;
 localparam logic [31:0] RV [NR] = '{32'h1, 32'h0, 32'hffff_fff0, 32'h0, 32'h0000_0100, 32'hdead_beef};
 localparam logic [31:0] WM [NR] = '{32'h0000_00ff, 32'h0, 32'hffff_ffff, 32'hffff_ffff, 32'h0000_ffff, 32'hffff_ffff}; endpackage
interface apb; logic psel, pen, pwr; logic [7:0] pa; logic [31:0] pwd, prd; logic prdy, perr; modport s(input psel, pen, pwr, pa, pwd, output prd, prdy, perr); endinterface
module regs import rp::*; (input clk, rstn, apb.s b, output logic irq, output logic [63:0] tim);
  logic [31:0] r [NR]; wire hit = b.pa[7:2] < NR && b.pa[1:0] == 0; wire [2:0] ix = b.pa[4:2]; logic w;
  assign b.prdy = b.psel & b.pen & w; assign b.perr = b.prdy & !hit; assign b.prd = b.prdy && !b.pwr && hit ? r[ix] : 0; assign tim = {r[TIMHI], r[TIMLO]};
  always_ff @(posedge clk or negedge rstn) if (!rstn) begin foreach (r[i]) r[i] <= RV[i]; irq <= 0; w <= 0; end else begin
    w <= b.psel & !w; if (r[CTRL][0]) {r[TIMHI], r[TIMLO]} <= tim + 64'(r[CTRL][7:4]) + 1;
    if (r[CTRL][1] && tim >= {16'h0, r[CMP][15:0], 32'h0}) begin irq <= 1; r[STAT][0] <= 1; end
    if (b.prdy & b.pwr & hit) begin r[ix] <= (r[ix] & ~WM[ix]) | (b.pwd & WM[ix]); if (ix == STAT) r[STAT] <= r[STAT] & ~b.pwd; if (ix == STAT && b.pwd[0]) irq <= 0; end
  end
endmodule
module t(input clk, rstn, sel, en, wr, input [7:0] a, input [31:0] wd, output [31:0] rd, output rdy, err, irq, output [63:0] tim);
  apb i(); assign i.psel = sel; assign i.pen = en; assign i.pwr = wr; assign i.pa = a; assign i.pwd = wd; assign rd = i.prd; assign rdy = i.prdy; assign err = i.perr; regs u(.clk, .rstn, .b(i), .irq, .tim);
endmodule
