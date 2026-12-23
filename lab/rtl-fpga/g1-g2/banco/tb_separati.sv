// banco di chip/separati: una scrittura e una lettura
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  ic dut(.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  initial begin
    @(negedge clk) @(negedge clk) $display("tb_ic: q %h", q);
    $finish;
  end
endmodule
