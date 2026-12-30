// clock gating with a latch, 8 domains, scan, idle counters, two clocks and gray pointers
module icg (input logic clk, en, te, output logic gclk); logic q; always_latch if (!clk) q = en | te; assign gclk = clk & q; endmodule
module sync2 #(parameter W = 1) (input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q); logic [W-1:0] m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q, m} <= '0; else {q, m} <= {m, d}; endmodule
module afifo #(parameter W = 32, A = 3) (input logic wclk, wrst_n, we, input logic [W-1:0] wd, output logic wfull, input logic rclk, rrst_n, re, output logic [W-1:0] rd, output logic rempty);
  logic [W-1:0] mem [1<<A]; logic [A:0] wb, wg, rb, rg, wgs, rgs, wbn, rbn;
  function automatic logic [A:0] gray(logic [A:0] b); return b ^ (b >> 1); endfunction
  assign wbn = wb + (A+1)'(we & ~wfull), rbn = rb + (A+1)'(re & ~rempty);
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wb <= 0; wg <= 0; wfull <= 0; end else begin wb <= wbn; wg <= gray(wbn); wfull <= gray(wbn) == {~rgs[A:A-1], rgs[A-2:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rb <= 0; rg <= 0; rempty <= 1; end else begin rb <= rbn; rg <= gray(rbn); rempty <= gray(rbn) == wgs; end
  sync2 #(A+1) s0 (.clk(rclk), .rst_n(rrst_n), .d(wg), .q(wgs)); sync2 #(A+1) s1 (.clk(wclk), .rst_n(wrst_n), .d(rg), .q(rgs));
  always_ff @(posedge wclk) if (we & ~wfull) mem[wb[A-1:0]] <= wd;
  assign rd = mem[rb[A-1:0]];
endmodule
module c10 (input logic clk, sclk, rst_n, te, input logic [7:0] v, input logic [7:0][31:0] d, input logic re, output logic [7:0][31:0] acc, output logic [31:0] rd, output logic empty, full, output logic [7:0] act);
  logic [7:0] gclk; logic [2:0] arb; logic [7:0] req; logic [31:0] md; logic push;
  for (genvar i = 0; i < 8; i++) begin : g
    logic [2:0] idle; assign act[i] = v[i] | idle != 0;
    always_ff @(posedge clk or negedge rst_n) if (!rst_n) idle <= 0; else if (v[i]) idle <= 3'd4; else if (idle != 0) idle <= idle - 1;
    icg u (.clk, .en(act[i]), .te, .gclk(gclk[i]));
    always_ff @(posedge gclk[i] or negedge rst_n) if (!rst_n) begin acc[i] <= 0; req[i] <= 0; end else if (v[i]) begin acc[i] <= acc[i] + d[i]; req[i] <= &d[i][1:0]; end else if (push && arb == i) req[i] <= 0;
  end
  always_comb begin arb = 0; push = 0; for (int i = 7; i >= 0; i--) if (req[i]) begin arb = 3'(i); push = !full; end md = acc[arb]; end
  afifo f (.wclk(clk), .wrst_n(rst_n), .we(push), .wd(md), .wfull(full), .rclk(sclk), .rrst_n(rst_n), .re, .rd, .rempty(empty));
endmodule
