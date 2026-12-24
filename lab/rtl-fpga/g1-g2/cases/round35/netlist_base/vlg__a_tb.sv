module cnt_mon(input clk, input [2:0] cnt, input [2:0] q);
  always @(posedge clk) $display("%0t mon cnt %0d q %0d", $time, cnt, q);
endmodule
bind vlg cnt_mon u_mon(.clk(clk), .cnt(count_reg), .q(q));
module tb;
  reg clk = 0, rst = 1, en = 1; wire [2:0] q;
  vlg dut(.clk(clk), .rst(rst), .en(en), .q(q));
  always #5 clk = ~clk;
  initial begin #12 rst = 0; #40 $finish; end
endmodule
