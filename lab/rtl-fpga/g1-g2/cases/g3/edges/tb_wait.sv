// processes that wait for an output that changes between two edges
module tb; reg clk = 0, rst = 1, en = 0; reg [3:0] step = 5; wire [3:0] next, now, shown; wire last; integer n = 0;
  e dut(.*); always #5 clk = ~clk;
  initial begin #12 rst = 0; forever begin #7 en = ~en; end end
  always begin @(posedge last); $display("%0t last up, now %h", $time, now); wait (!last); $display("%0t last down, now %h", $time, now); end
  always @(next) begin n = n + 1; $display("%0t next %h (%0d)", $time, next, n); if (n > 80) $finish; end
endmodule
