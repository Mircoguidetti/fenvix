`ifndef HMC_W
`define HMC_W 4
`endif
module tb;
  logic clk = 0, rst_n = 0, expired;
  wire [7:0] cnt;
  hmc dut(.clk(clk), .rst_n(rst_n), .cnt(cnt[`HMC_W-1:0]), .expired(expired));
  always #5 clk = ~clk;
  initial begin
    #12 rst_n = 1;
    #150 $display("tb_hmc: cnt %0d expired %0d", cnt[`HMC_W-1:0], expired); $finish;
  end
endmodule
