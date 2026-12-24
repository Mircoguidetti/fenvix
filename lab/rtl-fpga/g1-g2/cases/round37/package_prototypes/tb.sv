module tb;
  logic clk = 0; logic [7:0] d = 9, q;
  pp_pkg::item i = new;
  pp dut(.clk(clk), .d(d), .q(q));
  initial begin #5 clk = 1; #1 $display("q %0d P %0d %0d %0d", q, pp_pkg::P, i.get(), pp_pkg::abs(-3)); $finish; end
endmodule
