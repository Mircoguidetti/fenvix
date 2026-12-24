// bench after the chip: sizes its signals with the chip's macro, or 4 bits if the chip does not give it
`ifndef BS_WIDTH
`define BS_WIDTH 4
`endif
module tb;
  reg clk = 0; reg [`BS_WIDTH-1:0] d = 'h40; wire [`BS_WIDTH-1:0] q;
  bs2 dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_bs2: width %0d d %h q %h", `BS_WIDTH, d, q);
    $finish;
  end
endmodule
