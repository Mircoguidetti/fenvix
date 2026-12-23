// Banco di G1 per chip/scala.v: senza `timescale suo (prende quello del file compilato prima: il chip o il guscio),
// clock con `#5` senza unità, lettura a 120ns; `ifdef SC_PIU (la macro del file del chip). Con il chip: 12 cicli.
module tb;
  reg clk = 0;
  reg [7:0] d = 8'h20;
  wire [7:0] q;
  sc dut (.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  always @(negedge clk) d <= d + 8'd3;
  initial begin
`ifdef SC_PIU
    d = 8'h40;
`endif
    #120ns $display("tb_scala: a 120ns d %h q %h", d, q);
    $finish;
  end
endmodule
