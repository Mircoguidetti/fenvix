// bench after the chip: calls the chip package task and prints the time it took
`timescale 1ns/1ps
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  wt dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    wait_pkg::wait3();
    $display("tb_wt: q %h at %0t", q, $time);
    $finish;
  end
endmodule
