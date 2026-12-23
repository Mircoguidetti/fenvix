// Banco di G1 per chip/macro_banco.v, compilato dopo il chip: il numero di cicli e il tempo vengono dal file del chip.
module tb;
  reg clk = 0; reg [7:0] d = 8'h10; wire [7:0] q;
  mb dut(.clk(clk), .d(d), .q(q));
  integer k;
  initial begin
    for (k = 0; k < `MB_CICLI; k = k + 1) begin #5 clk = 1; #5 clk = 0; d = d + 8'h10; end
    $display("tb_mb: %0d cicli, q %h, a %0t", `MB_CICLI, q, $realtime);
    $finish;
  end
endmodule
