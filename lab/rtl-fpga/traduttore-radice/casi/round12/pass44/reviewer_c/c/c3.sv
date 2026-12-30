// command processor: descriptors as union, ring buffer in packed struct array, CSR block with W1C/RO, interrupts, watchdog, JTAG-like test register on own clock
package cp; typedef logic [31:0] w_t;
 typedef struct packed {logic [3:0] op; logic irq; logic [2:0] q; logic [7:0] len; logic [15:0] addr;} cmd_t;
 typedef struct packed {logic [3:0] op; logic [11:0] imm; logic [15:0] mask;} ctl_t;
 typedef union packed {w_t raw; cmd_t c; ctl_t k;} desc_t;
 localparam logic [7:0] A_CTRL = 'h00, A_STAT = 'h04, A_IE = 'h08, A_IS = 'h0c, A_HEAD = 'h10, A_TAIL = 'h14, A_CNT0 = 'h20;
endpackage
interface csr_if; logic psel, pen, pwr; logic [7:0] pa; logic [31:0] pwd, prd; logic rdy; modport m(output psel, pen, pwr, pa, pwd, input prd, rdy); modport s(input psel, pen, pwr, pa, pwd, output prd, rdy);
  function logic wr(); return psel & pen & pwr; endfunction endinterface
module csr import cp::*; #(parameter int NC = 4) (input logic clk, rst_n, csr_if.s b, output logic run, output logic [2:0] tail, input logic [2:0] head, input logic [3:0] ev, output logic irq, input logic [NC-1:0] inc);
  logic [3:0] ie, is; logic [31:0] cnt [NC]; logic hit; logic we; assign we = b.psel & b.pen & b.pwr; assign b.rdy = 1'b1;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin run <= 0; tail <= '0; ie <= '0; is <= '0; end
   else begin is <= (is & ~((we && b.pa == A_IS) ? b.pwd[3:0] : 4'h0)) | ev;
     if (we) case (b.pa) A_CTRL: run <= b.pwd[0]; A_IE: ie <= b.pwd[3:0]; A_TAIL: tail <= b.pwd[2:0]; default: ; endcase end
  for (genvar i = 0; i < NC; i++) begin : g always_ff @(posedge clk or negedge rst_n) if (~rst_n) cnt[i] <= '0; else if (we && b.pa == A_CNT0 + 8'(4*i)) cnt[i] <= b.pwd; else if (inc[i] && ~&cnt[i]) cnt[i] <= cnt[i] + 1; end
  always_comb begin b.prd = 32'hdead_beef; hit = 1;
    case (b.pa) A_CTRL: b.prd = {31'b0, run}; A_STAT: b.prd = {24'b0, head, 1'b0, tail, irq}; A_IE: b.prd = 32'(ie); A_IS: b.prd = 32'(is); A_HEAD: b.prd = 32'(head); A_TAIL: b.prd = 32'(tail);
      default: if (b.pa[7:4] == A_CNT0[7:4] && b.pa[3:2] < NC) b.prd = cnt[b.pa[3:2]]; else hit = 0; endcase
    if (!b.psel) b.prd = '0; end
  assign irq = |(is & ie);
endmodule
module c3 import cp::*; (input logic clk, rst_n, tck, trst_n, tms, tdi, output logic tdo, input logic psel, pen, pwr, input logic [7:0] pa, input logic [31:0] pwd, output logic [31:0] prd, output logic irq, input logic rwe, input logic [2:0] rwa, input desc_t rwd, output logic xv, input logic xr, output logic [15:0] xa, output logic [7:0] xl, output logic [15:0] maskq, output logic wdog);
  csr_if b (); assign {b.psel, b.pen, b.pwr, b.pa, b.pwd} = {psel, pen, pwr, pa, pwd}; assign prd = b.prd;
  desc_t [7:0] ring; desc_t cur; logic run; logic [2:0] head, tail; logic [3:0] ev; logic [7:0] wd; typedef enum logic [1:0] {FET, DEC, EXE, RET} s_e; s_e s, n;
  csr #(4) u_csr (.clk, .rst_n, .b(b), .run, .tail, .head, .ev, .irq, .inc({s == RET, xv & ~xr, xv & xr, run}));
  always_ff @(posedge clk) if (rwe) ring[rwa] <= rwd;
  always_comb begin n = s; ev = '0; unique case (s) FET: if (run && head != tail) n = DEC; DEC: n = s_e'(cur.c.op inside {4'h1, 4'h2, [4'h8:4'hb]} ? EXE : RET); EXE: if (xr) n = RET; RET: begin n = FET; ev[0] = cur.c.irq & cur.c.op != 4'hf; ev[1] = cur.k.op == 4'hf; end endcase ev[2] = wdog; ev[3] = 1'b0; end
  always_ff @(posedge clk, negedge rst_n) if (!rst_n) begin s <= FET; head <= '0; cur <= '0; maskq <= '1; wd <= '0; end else begin s <= n; if (s == FET) cur <= ring[head]; if (s == RET) begin head <= head + 3'd1; if (cur.k.op == 4'hf) maskq <= maskq & cur.k.mask | {4'b0, cur.k.imm}; end wd <= s == EXE ? wd + 1 : '0; end
  assign wdog = &wd[4:0]; assign xv = s == EXE; assign {xl, xa} = {cur.c.len, cur.c.addr};
  // tap
  typedef enum logic [3:0] {TLR, RTI, SDS, CDR, SDR, E1D, PDR, E2D, UDR, SIS, CIR, SIR, E1I, PIR, E2I, UIR} tap_e; tap_e t; logic [3:0] ir, irs; logic [31:0] dr; logic byp;
  always_ff @(posedge tck or negedge trst_n) if (!trst_n) t <= TLR; else case (t) TLR: t <= tms ? TLR : RTI; RTI: t <= tms ? SDS : RTI; SDS: t <= tms ? SIS : CDR; CDR: t <= tms ? E1D : SDR; SDR: t <= tms ? E1D : SDR; E1D: t <= tms ? UDR : PDR; PDR: t <= tms ? E2D : PDR; E2D: t <= tms ? UDR : SDR; UDR: t <= tms ? SDS : RTI;
     SIS: t <= tms ? TLR : CIR; CIR: t <= tms ? E1I : SIR; SIR: t <= tms ? E1I : SIR; E1I: t <= tms ? UIR : PIR; PIR: t <= tms ? E2I : PIR; E2I: t <= tms ? UIR : SIR; UIR: t <= tms ? SDS : RTI; endcase
  always_ff @(posedge tck) begin if (t == CIR) irs <= 4'b0101; else if (t == SIR) irs <= {tdi, irs[3:1]}; if (t == CDR) begin dr <= ir == 4'h2 ? 32'h1234_5677 : 32'(cur); byp <= 0; end else if (t == SDR) begin dr <= {tdi, dr[31:1]}; byp <= tdi; end end
  always_ff @(negedge tck or negedge trst_n) if (!trst_n) begin ir <= 4'h2; tdo <= 0; end else begin if (t == TLR) ir <= 4'h2; else if (t == UIR) ir <= irs; tdo <= t == SIR ? irs[0] : &ir ? byp : dr[0]; end
endmodule
