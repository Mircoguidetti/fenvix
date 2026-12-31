//C a05 clk=4@1,rclk=6@0
// async fifo with gray pointers + clock gate + scan
module icg(input clk, en, te, output gclk); logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module sync2 #(parameter W=4)(input clk, rst_n, input [W-1:0] d, output logic [W-1:0] q); logic [W-1:0] m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q, m} <= '0; else {q, m} <= {m, d}; endmodule
module a05 #(parameter W = 24, A = 3)(input clk, rclk, rst_n, te, input wv, input [W-1:0] wd, output logic wr, input rr, output logic rv, output logic [W-1:0] rd, output logic [A:0] lvl);
  function automatic logic [A:0] b2g(input logic [A:0] b); return b ^ (b >> 1); endfunction
  function automatic logic [A:0] g2b(input logic [A:0] g); for (int i = 0; i <= A; i++) g2b[i] = ^(g >> i); endfunction
  logic [W-1:0] m [1<<A]; logic [A:0] wp, rp, wg, rg, wgs, rgs; logic gw, gr;
  icg i0(clk, wv & wr, te, gw); icg i1(rclk, rr & rv, te, gr);
  always_ff @(posedge gw) if (wv & wr) m[wp[A-1:0]] <= wd;
  always_ff @(posedge gw or negedge rst_n) if (!rst_n) begin wp <= 0; wg <= 0; end else if (wv & wr) begin wp <= wp + 1; wg <= b2g(wp + 1'b1); end
  always_ff @(posedge gr or negedge rst_n) if (!rst_n) begin rp <= 0; rg <= 0; end else if (rr & rv) begin rp <= rp + 1; rg <= b2g(rp + 1'b1); end
  sync2 #(A+1) s0(rclk, rst_n, wg, wgs); sync2 #(A+1) s1(clk, rst_n, rg, rgs);
  assign wr = wg != {~rgs[A:A-1], rgs[A-2:0]}; assign rv = rg != wgs; assign rd = m[rp[A-1:0]];
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) lvl <= 0; else lvl <= wp - g2b(rgs);
endmodule
