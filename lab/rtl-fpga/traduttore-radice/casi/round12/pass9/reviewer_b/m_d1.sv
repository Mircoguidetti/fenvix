// asynchronous FIFO with gray pointers
module sync2 #(int W=1)(input clk, input rst_n, input [W-1:0] d, output logic [W-1:0] q); (* ASYNC_REG = "TRUE" *) logic [W-1:0] m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q, m} <= '0; else {q, m} <= {m, d}; endmodule
module t #(parameter A = 3, W = 8)(input wclk, rclk, input wrst_n, rrst_n, input push, pop, input [W-1:0] d, output logic [W-1:0] q, output logic full, empty, output [A:0] lvl);
  function automatic logic [A:0] g2b(input logic [A:0] g); for (int i = 0; i <= A; i++) g2b[i] = ^(g >> i); endfunction
  logic [W-1:0] m[1<<A]; logic [A:0] wb, wg, rb, rg, wgs, rgs; wire [A:0] wn = wb + (A+1)'(push & ~full), rn = rb + (A+1)'(pop & ~empty);
  always_ff @(posedge wclk or negedge wrst_n) if (!wrst_n) begin wb <= 0; wg <= 0; full <= 0; end else begin wb <= wn; wg <= wn ^ (wn >> 1); full <= (wn ^ (wn >> 1)) == {~rgs[A:A-1], rgs[A-2:0]}; end
  always_ff @(posedge rclk or negedge rrst_n) if (!rrst_n) begin rb <= 0; rg <= 0; empty <= 1; end else begin rb <= rn; rg <= rn ^ (rn >> 1); empty <= (rn ^ (rn >> 1)) == wgs; end
  always_ff @(posedge wclk) if (push & ~full) m[wb[A-1:0]] <= d; assign q = m[rb[A-1:0]]; assign lvl = wb - g2b(rgs);
  sync2 #(A+1) s1(.clk(wclk), .rst_n(wrst_n), .d(rg), .q(rgs)); sync2 #(A+1) s2(.clk(rclk), .rst_n(rrst_n), .d(wg), .q(wgs));
endmodule
