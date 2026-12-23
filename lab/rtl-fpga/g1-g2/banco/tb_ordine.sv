// banco di chip/ordine: lo stato raro (addr 4000_0010) che il confronto a caso non vede
module tb;
  reg clk = 0; reg [31:0] addr = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  oc dut(.clk(clk), .addr(addr), .d(d), .q(q));
  always #5 clk = ~clk;
  initial begin
    @(negedge clk) addr = 32'h4000_0010;
    @(negedge clk) $display("tb_oc: q %h", q);
    $finish;
  end
endmodule
