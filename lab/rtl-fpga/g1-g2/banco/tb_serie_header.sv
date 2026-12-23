// banco di chip/serie_header
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  vs dut(.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  initial begin repeat (3) @(negedge clk); $display("tb_vs: q %h", q); $finish; end
endmodule
