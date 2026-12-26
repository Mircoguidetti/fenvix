module tb;
  reg clk = 0, rst = 1; reg [7:0] d = 0; wire [7:0] q;
  cond dut(clk, rst, d, q);
  always #5 clk = ~clk;
  always @(negedge clk) begin $display("%0t %h", $time, q); d = d + 7; end
  initial begin #22 rst = 0; #200 $finish; end
endmodule
