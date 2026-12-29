// clock gate per lane, reset tree with synchronisers, async fifo gray, two clocks, perf counters with snapshot, trace
module icg (input logic clk, en, te, output logic gclk); logic l; always_latch if (!clk) l = en | te; assign gclk = clk & l; endmodule
module rsync (input logic clk, arst_n, tm, output logic rst_n); logic [1:0] f; always_ff @(posedge clk or negedge arst_n) if (!arst_n) f <= '0; else f <= {f[0],1'b1}; assign rst_n = tm ? arst_n : f[1]; endmodule
module afifo #(parameter int W=16, A=3) (input logic wclk, wrst_n, w, input logic [W-1:0] d, output logic full, input logic rclk, rrst_n, r, output logic [W-1:0] q, output logic empty);
  logic [W-1:0] m [1<<A]; logic [A:0] wb, wg, rb, rg, wg1, wg2, rg1, rg2; wire [A:0] wbn = wb + (A+1)'(w && !full); wire [A:0] rbn = rb + (A+1)'(r && !empty);
  always_ff @(posedge wclk) if (w && !full) m[wb[A-1:0]] <= d;
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wb<=0; wg<=0; rg1<=0; rg2<=0; full<=0; end else begin wb<=wbn; wg<=wbn^(wbn>>1); rg1<=rg; rg2<=rg1; full <= (wbn^(wbn>>1)) == {~rg2[A:A-1], rg2[A-2:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rb<=0; rg<=0; wg1<=0; wg2<=0; empty<=1; end else begin rb<=rbn; rg<=rbn^(rbn>>1); wg1<=wg; wg2<=wg1; empty <= (rbn^(rbn>>1)) == wg2; end
  assign q = m[rb[A-1:0]];
endmodule
module b04 (input logic clk, clk2, arst_n, te, input logic [3:0] len_, input logic [3:0][7:0] a, b, input logic rdy, snap, output logic [17:0] y, output logic yv, output logic [31:0] cyc, stall, act_, output logic [3:0][15:0] acc);
  logic rst1, rst2, full, empty; logic [3:0] gck; logic [17:0] s; logic [31:0] c0, c1, c2; logic push;
  rsync r1(.clk(clk), .arst_n, .tm(te), .rst_n(rst1)); rsync r2(.clk(clk2), .arst_n, .tm(te), .rst_n(rst2));
  for (genvar i=0;i<4;i++) begin : l icg g(.clk, .en(len_[i] & ~full), .te, .gclk(gck[i])); always_ff @(posedge gck[i] or negedge rst1) if (!rst1) acc[i] <= '0; else acc[i] <= acc[i] + a[i]*b[i]; end
  always_comb begin s='0; foreach (acc[i]) s += 18'(acc[i]); end
  always_ff @(posedge clk or negedge rst1) if (!rst1) push <= 0; else push <= |len_ & ~full;
  afifo #(18) f(.wclk(clk), .wrst_n(rst1), .w(push), .d(s), .full, .rclk(clk2), .rrst_n(rst2), .r(rdy), .q(y), .empty); assign yv = ~empty;
  always_ff @(posedge clk or negedge rst1) if (!rst1) {c0,c1,c2,cyc,stall,act_} <= '0; else begin c0 <= c0 + 1; if (push && full) c1 <= c1 + 1; c2 <= c2 + 32'($countones(len_)); if (snap) begin cyc <= c0; stall <= c1; act_ <= c2; {c0,c1,c2} <= '0; end end
endmodule
