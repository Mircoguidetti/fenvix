// SVA-free vector lane w/ interface functions, tasks with outputs, enum methods, unique0, foreach multi-dim, mailbox regs, nested struct arrays in ports
package lp;
  typedef struct packed { logic [3:0] tag; struct packed { logic signed [7:0] re, im; } c; } cpx_t;
  typedef enum logic [2:0] { IDLE = 3'd0, LOAD = 3'd1, BFLY = 3'd2, TWID = 3'd3, OUT = 3'd4 } fft_e;
  localparam logic signed [7:0] TWR [4] = '{8'sd127, 8'sd90, 8'sd0, -8'sd90}; localparam logic signed [7:0] TWI [4] = '{8'sd0, -8'sd90, -8'sd127, -8'sd90};
  function automatic cpx_t cmul(cpx_t a, int k); logic signed [16:0] r, i; cpx_t o; r = a.c.re * TWR[k] - a.c.im * TWI[k]; i = a.c.re * TWI[k] + a.c.im * TWR[k]; o.tag = a.tag; o.c.re = r[14:7]; o.c.im = i[14:7]; return o; endfunction
  function automatic logic signed [7:0] hadd(logic signed [7:0] a, b, logic s); logic signed [8:0] t; t = s ? a - b : a + b; return t[8:1]; endfunction
endpackage
interface hs_if #(parameter type T = logic); logic v, r; T d; modport src (output v, d, input r); modport snk (input v, d, output r); function automatic logic fire(); return v & r; endfunction endinterface
module h1 import lp::*; (input logic clk, rst_n, input cpx_t in, input logic iv, output logic ir, output cpx_t [7:0] o, output logic ov, input logic ora, output logic [7:0] st_name, output logic [2:0] stage);
  hs_if #(.T(cpx_t)) p (); assign p.v = iv; assign p.d = in; assign ir = p.r;
  cpx_t x [8]; fft_e s, n; logic [2:0] k; logic [1:0] stg; assign stage = 3'(stg);
  assign p.r = s inside {IDLE, LOAD}; assign st_name = s == s.first ? 8'h49 : s == s.last ? 8'h4f : 8'h42 + 8'(s);
  task automatic bfly(input cpx_t a, b, input int t, output cpx_t u, v); cpx_t d; u.tag = a.tag; u.c.re = hadd(a.c.re, b.c.re, 0); u.c.im = hadd(a.c.im, b.c.im, 0); d.tag = b.tag; d.c.re = hadd(a.c.re, b.c.re, 1); d.c.im = hadd(a.c.im, b.c.im, 1); v = cmul(d, t); endtask
  always_comb begin n = s; unique0 case (s) IDLE: if (p.fire()) n = LOAD; LOAD: if (p.v && k == 7) n = BFLY; BFLY: if (stg == 2) n = OUT; OUT: if (ora) n = IDLE; endcase end
  always_ff @(posedge clk or negedge rst_n) begin
    if (!rst_n) begin s <= IDLE; k <= '0; stg <= '0; foreach (x[i]) x[i] <= '0; end
    else begin s <= n;
      if (p.v && p.r) begin x[{k[0], k[1], k[2]}] <= p.d; k <= k + 3'd1; end
      if (s == BFLY) begin stg <= stg + 2'd1; if (stg == 2) stg <= '0;
        for (int g = 0; g < 8; g++) begin cpx_t u, v; automatic int d = 4 >> stg; if ((g & d) == 0) begin bfly(x[g], x[(g + d) & 7], (g & (d - 1)) << stg, u, v); x[g] <= u; x[(g + d) & 7] <= v; end end end end end
  assign ov = s == OUT; always_comb foreach (o[i]) o[i] = x[i];
endmodule
