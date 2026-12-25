module tb;
  logic clk, rst;
  logic [3:0] d, q;
  acc dut (.clk, .rst, .d, .q);
  initial begin clk = 0; forever begin #5; clk = ~clk; end end
  initial begin
    rst = 1; d = 4'd1;
    @(negedge clk); rst = 0;
    repeat (4) begin @(negedge clk); $display("q %0d", q); end
    $finish;
  end
endmodule
