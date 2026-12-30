// CSR block with generated address decode, packed union, W1C, RO, interrupt, APB-like, per channel perf counters with saturation
package cs; typedef struct packed {logic [15:0] rsv; logic [7:0] th; logic [4:0] md; logic ie, clr, en;} c_t; typedef union packed {c_t f; logic [31:0] w;} cu_t; typedef enum logic [7:0] {CTL = 8'h0, STA = 8'h4, CNT = 8'h8, THR = 8'hC} ad_e; endpackage
module g04 import cs::*; #(parameter int N = 8) (input logic clk, rst_n, psel, pen, pwr, input logic [11:0] pa, input logic [31:0] pwd, input logic [3:0] ps, output logic [31:0] prd, output logic prdy, perr, input logic [N-1:0] ev, input logic [N-1:0][3:0] inc, output logic irq);
  cu_t c [N]; logic [N-1:0] st; logic [N-1:0][31:0] ct; logic [31:0] ne; wire acc = psel && pen; wire [3:0] ch = pa[11:8]; wire ad_e of = ad_e'(pa[7:0]);
  function automatic logic [31:0] mg(input logic [31:0] o, n, input logic [3:0] b); for (int i = 0; i < 4; i++) mg[8*i+:8] = b[i] ? n[8*i+:8] : o[8*i+:8]; endfunction
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin c <= '{default: 32'h0000_1000}; st <= '0; ct <= '0; end else begin
    for (int i = 0; i < N; i++) begin c[i].f.clr <= 0; if (c[i].f.en) begin if (ev[i]) begin automatic logic [32:0] s = ct[i] + inc[i]; ct[i] <= s[32] ? '1 : s[31:0]; end if (ct[i][31:24] >= c[i].f.th) st[i] <= 1; end if (c[i].f.clr) ct[i] <= '0; end
    if (acc && pwr && ch < N) case (of) CTL: c[ch].w <= mg(c[ch].w, pwd, ps) & 32'h0000_ffff; STA: st <= st & ~pwd[N-1:0]; CNT: ct[ch] <= mg(ct[ch], pwd, ps); default: ; endcase end
  always_comb begin prd = '0; perr = 0; if (ch < N) unique case (of) CTL: prd = c[ch].w; STA: prd = 32'(st); CNT: prd = ct[ch]; THR: prd = {24'b0, c[ch].f.th}; default: perr = acc; endcase else perr = acc; irq = 0; for (int i = 0; i < N; i++) irq |= st[i] & c[i].f.ie; end
  assign prdy = 1'b1;
endmodule
