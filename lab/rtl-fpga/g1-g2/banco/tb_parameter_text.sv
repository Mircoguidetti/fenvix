`ifndef PMT_P
`define PMT_P
`endif
module tb;
  logic clk = 0;
  wire [15:0] q;
  pmt `PMT_P dut(.clk(clk), .d(16'd1), .q(q));
  always #5 clk = ~clk;
  initial begin
    #32 $display("tb_pmt: q %0d", q);
    $display("bits %0d %0d %0d %0d %0d %0d", $bits(dut.ZERO), $bits(dut.PAREN), $bits(dut.HEX), $bits(dut.PLUS),
             $bits(dut.MINUS), $bits(dut.OFFSET));
    $finish;
  end
endmodule
