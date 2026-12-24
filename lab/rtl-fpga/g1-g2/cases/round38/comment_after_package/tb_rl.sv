module tb; logic clk=0; logic [7:0] d=4; wire [7:0] q; rl dut(.clk(clk),.d(d),.q(q));
  initial begin #3 clk=1; #2 $display("q %0d N %0d V %f", q, rl_pkg::N, rl_pkg::V); $finish; end endmodule
