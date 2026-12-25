module tb; reg clk = 0, cs_n = 1, load = 1; reg [7:0] tx = 8'ha5; wire miso; wire [2:0] bitn; integer n;
  spis dut(.*); always #5 clk = ~clk;
  pullup (miso);
  initial begin #12 load = 0; $display("idle: miso %b", miso); if (miso !== 1'b1) $display("ERROR: miso not released");
    cs_n = 0; for (n = 0; n < 8; n = n + 1) begin #1 $write("%b", miso); #9; end cs_n = 1; #1 $display(" idle: miso %b", miso); $finish; end
endmodule
