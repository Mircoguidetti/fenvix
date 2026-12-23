// Banco di G1 per chip/macro_tolta.v, compilato dopo il chip.
module tb;
  reg clk = 0; reg [7:0] d = 8'h10; wire [7:0] q;
  mt dut(.clk(clk), .d(d), .q(q));
  integer k;
  initial begin
    for (k = 0; k < 4; k = k + 1) begin #5 clk = 1; #5 clk = 0; d = d + 8'h10; end
`ifdef MT_PIU
    $display("tb_mt: q %h, MT_PIU definita", q);
`else
    $display("tb_mt: q %h, MT_PIU non definita", q);
`endif
    $finish;
  end
endmodule
