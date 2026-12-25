// asynchronous fifo with gray pointers, and a byte-enable ram
module e02 #(parameter A=3, W=16)(input wclk, wrst, rclk, rrst, input we, re, input [W-1:0] d, input [W/8-1:0] be, output reg [W-1:0] q, output full, empty);
  reg [W-1:0] m [0:(1<<A)-1]; reg [A:0] wb, wg, rb, rg, wq1, wq2, rq1, rq2; integer i;
  wire [A:0] wn = wb + (we & ~full), rn = rb + (re & ~empty);
  assign full = wg == {~rq2[A:A-1], rq2[A-2:0]}; assign empty = rg == wq2;
  always @(posedge wclk or posedge wrst) if (wrst) {wb, wg, rq1, rq2} <= 0; else begin wb <= wn; wg <= wn ^ (wn >> 1); {rq2, rq1} <= {rq1, rg}; end
  always @(posedge rclk or posedge rrst) if (rrst) {rb, rg, wq1, wq2} <= 0; else begin rb <= rn; rg <= rn ^ (rn >> 1); {wq2, wq1} <= {wq1, wg}; end
  always @(posedge wclk) if (we & ~full) for (i = 0; i < W/8; i = i + 1) if (be[i]) m[wb[A-1:0]][i*8 +: 8] <= d[i*8 +: 8];
  always @(posedge rclk) if (re & ~empty) q <= m[rb[A-1:0]];
endmodule
