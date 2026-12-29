module sync2 #(parameter W=4)(input logic clk, rst_n, input logic [W-1:0] d, output logic [W-1:0] q); logic [W-1:0] m; always_ff @(posedge clk or negedge rst_n) if (!rst_n) {q,m} <= '0; else {q,m} <= {m,d}; endmodule
module afifo #(parameter W=16, A=3)(input logic clk, clk2, rst_n, input logic we, input logic [W-1:0] d, output logic full, input logic re, output logic [W-1:0] q, output logic empty);
  logic [W-1:0] mem [1<<A]; logic [A:0] wb, wg, rb, rg, wgn, rgn, wbn, rbn, wq2, rq2;
  function automatic [A:0] b2g(input [A:0] b); return b ^ (b >> 1); endfunction
  assign wbn = wb + (A+1)'(we & ~full); assign wgn = b2g(wbn); assign rbn = rb + (A+1)'(re & ~empty); assign rgn = b2g(rbn);
  sync2 #(A+1) s1(clk, rst_n, rg, wq2); sync2 #(A+1) s2(clk2, rst_n, wg, rq2);
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wb<=0; wg<=0; full<=0; end else begin wb<=wbn; wg<=wgn; full <= wgn == {~wq2[A:A-1], wq2[A-2:0]}; end
  always_ff @(posedge clk2 or negedge rst_n) if (!rst_n) begin rb<=0; rg<=0; empty<=1; end else begin rb<=rbn; rg<=rgn; empty <= rgn == rq2; end
  always_ff @(posedge clk) if (we & ~full) mem[wb[A-1:0]] <= d; assign q = mem[rb[A-1:0]];
endmodule
