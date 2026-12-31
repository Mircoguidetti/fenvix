// dual clock async fifo with gray pointers
module sync2 #(parameter W=4)(input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q);
  (* ASYNC_REG = "TRUE" *) logic [W-1:0] m;
  always_ff @(posedge clk, negedge rst_n) if (~rst_n) {q,m} <= '0; else {q,m} <= {m,d};
endmodule
module t(input wclk, wrst_n, rclk, rrst_n, input winc, rinc, input [7:0] wdata, output logic [7:0] rdata, output logic wfull, rempty, output logic [3:0] wcnt);
  logic [3:0] wbin, wptr, rbin, rptr, wq, rq; logic [7:0] mem[0:7];
  function automatic logic [3:0] b2g(input logic [3:0] b); return b ^ (b >> 1); endfunction
  function automatic logic [3:0] g2b(input logic [3:0] g); for (int i=0;i<4;i++) g2b[i] = ^(g >> i); endfunction
  sync2 #(4) s0(.clk(wclk), .rst_n(wrst_n), .d(rptr), .q(rq)), s1(.clk(rclk), .rst_n(rrst_n), .d(wptr), .q(wq));
  wire [3:0] wbn = wbin + 4'(winc && !wfull), rbn = rbin + 4'(rinc && !rempty);
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wbin<=0; wptr<=0; wfull<=0; end else begin wbin<=wbn; wptr<=b2g(wbn); wfull <= b2g(wbn)=={~rq[3:2],rq[1:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rbin<=0; rptr<=0; rempty<=1; end else begin rbin<=rbn; rptr<=b2g(rbn); rempty <= b2g(rbn)==wq; end
  always_ff @(posedge wclk) if (winc & ~wfull) mem[wbin[2:0]] <= wdata;
  assign rdata = mem[rbin[2:0]]; assign wcnt = wbin - g2b(rq);
endmodule
//CLK=wclk=2,rclk=6@1
