module nln_mon(input [7:0] y); initial #22 $display("mon %m %0d", y); endmodule
module tb;
  reg clk = 0; reg [7:0] d = 8'd3; wire [7:0] q;
  nln dut(.clk(clk), .d(d), .q(q));
  bind nln_leaf nln_mon m(.y(8'd7));
  always #5 clk = ~clk;
  initial begin #52 $display("tb_nln: q %0d", q); $finish; end
endmodule
