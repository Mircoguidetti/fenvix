// banco di chip/cartella_lavoro
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  ord2 dut(.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  initial begin repeat (3) @(negedge clk); $display("tb_ord2: q %h", q); $finish; end
endmodule
