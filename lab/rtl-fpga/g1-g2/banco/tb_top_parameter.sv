// the bench sets the chip parameter to another value
module tb;
  reg clk = 0; reg [7:0] d = 1; wire [7:0] q;
  pm #(.STEP(8'd5)) dut(.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  initial begin #42 $display("tb_pm: q %0d", q); $finish; end
endmodule
