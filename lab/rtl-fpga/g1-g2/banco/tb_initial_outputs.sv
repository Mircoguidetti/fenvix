module tb;
  logic clk = 0, rst_n = 0, ready, late;
  logic [7:0] q;
  logic [3:0] n;
  integer rises = 0, lates = 0;
  iou dut(.clk(clk), .rst_n(rst_n), .ready(ready), .q(q), .Q(n), .late(late));
`ifdef WRITE0
  initial dut.q = 8'h40;    // at time 0, before the chip's own `initial`: lost, with the chip too
`endif
  always #5 clk = ~clk;
  always @(posedge ready) rises = rises + 1;
  always @(posedge late) lates = lates + 1;
  always @(q) $display("%0t q %0d", $time, q);
  always @(n) $display("%0t Q %0d", $time, n);
  initial begin
    #1 $display("tb_iou: at 1 rises %0d %0d", rises, lates);
    #11 rst_n = 1;
    #40 $display("tb_iou: q %0d Q %0d rises %0d %0d", q, n, rises, lates); $finish;
  end
endmodule
