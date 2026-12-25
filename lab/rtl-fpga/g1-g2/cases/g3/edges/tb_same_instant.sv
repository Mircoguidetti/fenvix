// one process: the inputs change 1 after the edge with = (at the edge it is a race: the chip alone gives other lines with
// -fno-gate or --public-flat-rw), then again before the next one, and twice in an instant
module tb; reg clk = 0, rst = 1, en = 0; reg [3:0] step = 1; wire [3:0] next, now, shown; wire last; integer n;
  e dut(.*); always #5 clk = ~clk;
  initial begin
    for (n = 0; n < 60; n = n + 1) begin
      @(posedge clk) #1 en = n[0]; step = n[3:0]; rst = n == 0 || n == 40;
      #0 $display("%0t a %h %b %h %h", $time, next, last, now, shown);
      #1 $display("%0t b %h %b %h %h", $time, next, last, now, shown);
      en = 1; #0 step = step ^ 4'h5; #0 $display("%0t c %h %b %h %h", $time, next, last, now, shown);
      @(negedge clk) en = n[1]; #2 $display("%0t d %h %b %h %h", $time, next, last, now, shown);
    end
    $finish;
  end
endmodule
