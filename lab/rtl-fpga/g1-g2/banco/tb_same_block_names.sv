module sbn_mon #(parameter ID = 0) (); initial $display("mon%0d %m", ID); endmodule
module tb;
  logic clk = 0; logic [7:0] d = 8'd3; logic [7:0] q;
  sbn dut(.clk(clk), .d(d), .q(q));
  bind sbn_half sbn_mon #(1) m();
  bind sbn_full sbn_mon #(2) m();
  always #5 clk = ~clk;
  initial begin #82 $display("tb_sbn: q %0d", q); $finish; end
endmodule
