// banco di chip/eredita: mezzo periodo 1.2345 per 10000 ns
`timescale 1ns/1ns
module tb;
  reg clk = 0; reg [7:0] d = 8'h00; wire [7:0] q;
  integer n = 0;
  cs dut(.clk(clk), .d(d), .q(q));
  always #1.2345 clk = ~clk;
  always @(posedge clk) begin n = n + 1; d = d + 1; end
  initial begin #10000; $display("tb_er: fronti %0d q %h", n, q); $finish; end
endmodule
