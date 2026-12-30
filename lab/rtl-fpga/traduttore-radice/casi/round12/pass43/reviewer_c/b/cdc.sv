module cg (input clk, en, te, output gclk);
  reg l; always_latch if (!clk) l = en | te; assign gclk = clk & l;
endmodule
module sync2 #(parameter W = 1) (input clk, rst_n, input [W-1:0] d, output reg [W-1:0] q);
  reg [W-1:0] m; always @(posedge clk or negedge rst_n) if (!rst_n) {q, m} <= 0; else {q, m} <= {m, d};
endmodule
module afifo #(parameter DW = 32, AW = 3) (input wclk, wrst_n, winc, input [DW-1:0] wdata, output reg wfull, output [AW:0] wlevel,
  input rclk, rrst_n, rinc, output [DW-1:0] rdata, output reg rempty, input te, output reg [15:0] rsum);
  reg [DW-1:0] mem [0:(1<<AW)-1];
  reg [AW:0] wbin, wptr, rbin, rptr; wire [AW:0] rq, wq;
  function automatic [AW:0] b2g(input [AW:0] b); b2g = b ^ (b >> 1); endfunction
  function automatic [AW:0] g2b(input [AW:0] g); for (int i = 0; i <= AW; i++) g2b[i] = ^(g >> i); endfunction
  wire gw, gr; cg u_w (wclk, winc & ~wfull, te, gw); cg u_r (rclk, rinc & ~rempty, te, gr);
  always @(posedge gw) mem[wbin[AW-1:0]] <= wdata;
  wire [AW:0] wbn = wbin + (winc & ~wfull), rbn = rbin + (rinc & ~rempty);
  always @(posedge wclk or negedge wrst_n) if (!wrst_n) {wbin, wptr, wfull} <= 0; else begin wbin <= wbn; wptr <= b2g(wbn); wfull <= b2g(wbn) == {~rq[AW:AW-1], rq[AW-2:0]}; end
  always @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rbin <= 0; rptr <= 0; rempty <= 1; end else begin rbin <= rbn; rptr <= b2g(rbn); rempty <= b2g(rbn) == wq; end
  sync2 #(AW+1) s1 (wclk, wrst_n, rptr, rq), s2 (rclk, rrst_n, wptr, wq);
  assign rdata = mem[rbin[AW-1:0]]; assign wlevel = wbin - g2b(rq);
  always @(posedge gr or negedge rrst_n) if (!rrst_n) rsum <= 0; else rsum <= rsum + rdata[15:0] + rdata[DW-1:16];
endmodule
