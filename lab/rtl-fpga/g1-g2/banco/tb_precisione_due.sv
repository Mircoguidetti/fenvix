// banco di chip/precisione_due: 400 MHz, mezzo periodo 1.25 ns, che con la precisione 100ps diventa 1.3
`timescale 1ns/100ps
module tb;
  reg clk = 0; reg [7:0] d = 0; wire [7:0] q; integer n = 0;
  prec dut(.clk(clk), .d(d), .q(q));
  always #1.25 clk = ~clk;
  always @(posedge clk) begin d <= d + 8'd3; n <= n + 1; end
  initial begin #100; $display("tb_prec: a 100ns %0d fronti, q %h", n, q); $finish; end
endmodule
