// Banco di G1 per chip/unita.sv: senza `timescale, `#5` senza unità, lettura a 120ns (con il chip: 12 cicli).
module tb;
  reg clk = 0;
  reg [7:0] d = 8'h20;
  wire [7:0] q;
  tu dut (.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  always @(negedge clk) d <= d + 8'd3;
  initial begin
    #120ns $display("tb_tu: a 120ns d %h q %h t=%0t", d, q, $time);
    $finish;
  end
endmodule
