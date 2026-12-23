// Banco di G1 per chip/macro_dentro.v.
module tb;
  reg clk = 0; reg [7:0] d = 8'h10; wire [7:0] q;
  md dut(.clk(clk), .d(d), .q(q));
  integer k;
  initial begin
    for (k = 0; k < 4; k = k + 1) begin #5 clk = 1; #5 clk = 0; d = d + 8'h10; end
    $display("tb_md: q %h", q);
    $finish;
  end
endmodule
