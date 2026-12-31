// async fifo, gray pointers, fwft, written with functions and generate
module sync2 #(parameter int W=1, S=2)(input logic c, rn, input logic [W-1:0] d, output logic [W-1:0] q);
  (* async_reg *) logic [S-1:0][W-1:0] ff;
  always_ff @(posedge c or negedge rn) if (!rn) ff <= '0; else ff <= {ff[S-2:0], d};
  assign q = ff[S-1];
endmodule
module fifo1 #(parameter int DW=12, AW=3)(input logic wc, wrn, rc, rrn, push, pop, input logic [DW-1:0] din, output logic [DW-1:0] dout, output logic full, empty, output logic [AW:0] wlev, rlev);
  typedef logic [AW:0] p_t;
  function automatic p_t b2g(p_t b); return b ^ (b >> 1); endfunction
  function automatic p_t g2b(p_t g); p_t b; b[AW] = g[AW]; for (int i = AW-1; i >= 0; i--) b[i] = b[i+1] ^ g[i]; return b; endfunction
  logic [DW-1:0] mem [2**AW];
  p_t wb, wg, rb, rg, wg_r, rg_w, wn, rn;
  sync2 #(.W(AW+1)) s1(.c(rc), .rn(rrn), .d(wg), .q(wg_r));
  sync2 #(.W(AW+1), .S(3)) s2(.c(wc), .rn(wrn), .d(rg), .q(rg_w));
  assign wn = wb + p_t'(push & ~full), rn = rb + p_t'(pop & ~empty);
  always_ff @(posedge wc or negedge wrn) if (!wrn) {wb, wg, full} <= '0; else begin wb <= wn; wg <= b2g(wn); full <= b2g(wn) == {~rg_w[AW:AW-1], rg_w[AW-2:0]}; end
  always_ff @(posedge wc) if (push && !full) mem[wb[AW-1:0]] <= din;
  always_ff @(posedge rc or negedge rrn) if (!rrn) begin rb <= '0; rg <= '0; empty <= 1'b1; end else begin rb <= rn; rg <= b2g(rn); empty <= b2g(rn) == wg_r; end
  assign dout = mem[rb[AW-1:0]];
  assign wlev = wb - g2b(rg_w), rlev = g2b(wg_r) - rb;
endmodule
