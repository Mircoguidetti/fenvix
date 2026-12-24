module tb;
  logic clk = 0; logic [7:0] d = 1; wire [7:0] q;
  chip dut(.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  initial begin #42 `LOG("end");
`ifdef VERBOSE
 $display("verbose");
`endif
 $display("q %0d", q); $finish; end
endmodule
