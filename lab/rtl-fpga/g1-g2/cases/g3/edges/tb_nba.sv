// the bench changes the inputs at the edge with <= and reads at the edge and half a cycle later
module tb; reg clk = 0, rst = 1, en = 0; reg [3:0] step = 1; wire [3:0] next, now, shown; wire last; integer n = 0;
  e dut(.*); always #5 clk = ~clk;
  always @(posedge clk) begin
    $display("%0t up %h %b %h %h", $time, next, last, now, shown);
    n <= n + 1; rst <= n < 2; en <= n[0] | n[2]; if (last) step <= step + 3; if (n > 60) $finish;
  end
  always @(negedge clk) $display("%0t down %h %b %h %h", $time, next, last, now, shown);
endmodule
