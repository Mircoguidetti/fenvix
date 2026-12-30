// AXI-lite register file with an interface, enum decode, W1C interrupts, performance counters of 48 bits read in two halves, shadow copy
interface axil #(parameter A = 12) (input logic clk, rst_n); logic awv, awr, wv, wr, bv, br, arv, arr, rv, rr; logic [A-1:0] awa, ara; logic [31:0] wd, rd; logic [3:0] ws; logic [1:0] bresp, rresp;
  modport s (input clk, rst_n, awv, awa, wv, wd, ws, br, arv, ara, rr, output awr, wr, bv, bresp, arr, rv, rd, rresp, import mrg);
  function automatic logic [31:0] mrg(logic [31:0] o, n, logic [3:0] s); for (int i = 0; i < 4; i++) mrg[8*i +: 8] = s[i] ? n[8*i +: 8] : o[8*i +: 8]; endfunction
endinterface
package csrp; typedef enum logic [11:0] {CTRL = 12'h000, STAT = 12'h004, IEN = 12'h008, IST = 12'h00c, BASEL = 12'h010, BASEH = 12'h014, PERF = 12'h100} ad_e;
  typedef struct packed { logic [7:0] ver; logic [11:0] rsv; logic [3:0] prio; logic [4:0] core; logic abort, start, en; } ctrl_t; endpackage
module csr import csrp::*; #(parameter NC = 8) (axil.s b, input logic [7:0] irq_i, input logic [NC-1:0][3:0] inc, output ctrl_t ctrl, output logic [63:0] base, output logic irq, output logic go);
  logic [7:0] ist, ien; logic [47:0] pc [NC]; logic [15:0] shadow; logic wen; logic [11:0] wa; logic err; logic [31:0] rm;
  assign wen = b.awv & b.wv & ~b.bv, b.awr = wen, b.wr = wen, wa = {b.awa[11:2], 2'b00}, b.arr = ~b.rv | b.rr, irq = |(ist & ien);
  wire pick = b.ara[11:8] == 4'h1; wire [2:0] pi = b.ara[5:3];
  always_comb begin rm = '0; err = 0; unique case ({b.ara[11:2], 2'b00}) CTRL: rm = ctrl; STAT: rm = {24'd0, irq_i}; IEN: rm = 32'(ien); IST: rm = 32'(ist); BASEL: rm = base[31:0]; BASEH: rm = base[63:32]; default: if (pick) rm = b.ara[2] ? {16'd0, shadow} : pc[pi][31:0]; else err = 1; endcase end
  always_ff @(posedge b.clk or negedge b.rst_n)
    if (!b.rst_n) begin ctrl <= '{ver: 8'h12, prio: 4'd3, default: '0}; ien <= '0; ist <= '0; base <= '0; go <= 0; b.bv <= 0; b.bresp <= 0; b.rv <= 0; b.rd <= '0; b.rresp <= 0; shadow <= '0; for (int i = 0; i < NC; i++) pc[i] <= '0; end
    else begin
      go <= 0; ctrl.start <= 0; if (b.bv & b.br) b.bv <= 0; if (b.rv & b.rr) b.rv <= 0;
      for (int i = 0; i < NC; i++) pc[i] <= pc[i] + 48'(inc[i]);
      ist <= ist | irq_i;
      if (wen) begin b.bv <= 1; b.bresp <= 2'b00; case (wa)
        CTRL: begin automatic ctrl_t n = ctrl_t'(b.mrg(ctrl, b.wd, b.ws)); ctrl <= n; ctrl.ver <= ctrl.ver; ctrl.rsv <= '0; go <= n.start & n.en; end
        IEN: if (b.ws[0]) ien <= b.wd[7:0]; IST: ist <= (ist & ~(b.wd[7:0] & {8{b.ws[0]}})) | irq_i; BASEL: base[31:0] <= b.mrg(base[31:0], b.wd, b.ws); BASEH: base[63:32] <= b.mrg(base[63:32], b.wd, b.ws);
        default: if (b.awa[11:8] == 4'h1) pc[b.awa[5:3]] <= '0; else b.bresp <= 2'b10; endcase end
      if (b.arv & b.arr) begin b.rv <= 1; b.rd <= rm; b.rresp <= {err, 1'b0}; if (pick && !b.ara[2]) shadow <= pc[pi][47:32]; end
    end
endmodule
module f04 import csrp::*; (input logic clk, rst_n, awv, wv, br, arv, rr, input logic [11:0] awa, ara, input logic [31:0] wd, input logic [3:0] ws, input logic [7:0] irq_i, input logic [7:0][3:0] inc, output logic awr, bv, arr, rv, irq, go, output logic [1:0] bresp, rresp, output logic [31:0] rd, output ctrl_t ctrl, output logic [63:0] base);
  axil b (.*); csr u (.b(b), .*); assign b.awv = awv, b.wv = wv, b.br = br, b.arv = arv, b.rr = rr, b.awa = awa, b.ara = ara, b.wd = wd, b.ws = ws;
  assign awr = b.awr, bv = b.bv, arr = b.arr, rv = b.rv, bresp = b.bresp, rresp = b.rresp, rd = b.rd;
endmodule
