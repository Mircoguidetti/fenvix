`ifndef BUS_N
`define BUS_N 20
`endif
module tb;
  reg clk = 0; reg [7:0] d = 8'h01; wire [7:0] q;
  ld dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (`BUS_N) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_ld3: %0d cycles, q %h", `BUS_N, q);
    $finish;
  end
endmodule
