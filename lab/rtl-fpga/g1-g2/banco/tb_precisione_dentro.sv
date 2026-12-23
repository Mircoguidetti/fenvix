// banco di chip/precisione_dentro.sv: come banco/tb_precisione.sv, con il modulo pd
`timescale 1ns/1ns
module tb;
  reg clk = 0; reg [7:0] d = 0; wire [7:0] q; integer n = 0;
  pd dut(.clk(clk), .d(d), .q(q));
  always #2.4 clk = ~clk;
  always @(posedge clk) begin d <= d + 8'd3; n <= n + 1; end
  initial begin #100; $display("tb_prec: a 100ns %0d fronti, q %h", n, q); $finish; end
endmodule
