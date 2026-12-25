module tb; reg clk = 0; reg rst = 1; reg [7:0] in = 3; reg sel = 0; reg [3:0] ra = 0; reg we = 0;
  wire [7:0] q, y, thru, fromreg, rd; wire signed [10:3] sg; wire ready; wire [8:0] half; integer k, seed = 7;
  mix dut(.*);
  always #5 clk = ~clk;
  task show(input [31:0] t); $display("%0t %0d q%h y%h t%h f%h rd%h sg%0d r%b h%h", $time, t, q, y, thru, fromreg, rd, sg, ready, half); endtask
  always @(y) $display("%0t y=%h", $time, y);
  always @(posedge clk) begin show(0); if (k > 20) in <= in + 1; end
  always @(negedge clk) show(1);
  initial begin
    for (k = 0; k < 300; k = k + 1) begin
      #1 {in, sel, ra, we} = $random(seed); #1 show(2); #2 sel = ~sel; ra = $random(seed); #0 show(3); #2 in = $random(seed); #2 show(4);
      if (k == 10) rst = 0; if (k % 50 == 49) rst = 1; if (k % 50 == 3) rst = 0;
    end $finish; end
endmodule
