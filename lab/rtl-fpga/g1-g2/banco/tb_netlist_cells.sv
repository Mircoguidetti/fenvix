module mon; initial $display("mon %m"); endmodule
module tb;
  logic clk = 0, rst = 1, d = 0;
  wire [8:0] q;
  nlc dut(.clk(clk), .rst(rst), .d(d), .q(q));
  bind nlc_dffr mon m();
  bind nlc_dffs mon m();
  bind nlc_dff mon m();
  always #5 clk = ~clk;
  always @(negedge clk) $display("tb_nlc: %0t q %b", $time, q);
  initial begin #12 rst = 0; d = 1; #60 $finish; end
endmodule
