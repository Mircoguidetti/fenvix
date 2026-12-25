module sha(input logic clk, rst, start, input logic [511:0] blk, output logic [255:0] h, output logic done);
  localparam logic [31:0] K [16] = '{32'h428a2f98,32'h71374491,32'hb5c0fbcf,32'he9b5dba5,32'h3956c25b,32'h59f111f1,32'h923f82a4,32'hab1c5ed5,32'hd807aa98,32'h12835b01,32'h243185be,32'h550c7dc3,32'h72be5d74,32'h80deb1fe,32'h9bdc06a7,32'hc19bf174};
  typedef logic [31:0] w_t; w_t w [0:15]; w_t a, b, c, d, e, f, g, hh; logic [5:0] t; logic busy;
  function automatic w_t rotr(w_t x, int n); return (x >> n) | (x << (32 - n)); endfunction
  `define S0(x) (rotr(x,2)^rotr(x,13)^rotr(x,22))
  `define S1(x) (rotr(x,6)^rotr(x,11)^rotr(x,25))
  w_t t1, t2, wn; always_comb begin wn = (rotr(w[14],17)^rotr(w[14],19)^(w[14]>>10)) + w[9] + (rotr(w[1],7)^rotr(w[1],18)^(w[1]>>3)) + w[0]; t1 = hh + `S1(e) + ((e & f) ^ (~e & g)) + K[t[3:0]] + w[0]; t2 = `S0(a) + ((a & b) ^ (a & c) ^ (b & c)); end
  always_ff @(posedge clk) if (rst) begin busy <= 0; done <= 0; t <= 0; {a,b,c,d,e,f,g,hh} <= '0; end else if (start && !busy) begin busy <= 1; done <= 0; t <= 0; for (int i = 0; i < 16; i++) w[i] <= blk[511 - 32*i -: 32]; {a,b,c,d,e,f,g,hh} <= 256'h6a09e667bb67ae853c6ef372a54ff53a510e527f9b05688c1f83d9ab5be0cd19; end
    else if (busy) begin {a,b,c,d,e,f,g,hh} <= {t1 + t2, a, b, c, d + t1, e, f, g}; for (int i = 0; i < 15; i++) w[i] <= w[i+1]; w[15] <= wn; t <= t + 1; if (&t) begin busy <= 0; done <= 1; end end
  assign h = {a,b,c,d,e,f,g,hh};
endmodule
