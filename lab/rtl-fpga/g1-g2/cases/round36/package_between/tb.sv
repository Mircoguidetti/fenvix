module tb;
  logic clk = 0; logic [15:0] q;
  pb dut(.clk(clk), .q(q));
  always #5 clk = ~clk;
  always @(posedge clk) #1 $display("%0t q %h", $time, q);
  initial #22 begin $display("W %0d", pb_pkg::W); $finish; end;
endmodule
