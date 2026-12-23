// Banco di G1 per chip/spinta.v: l'ingresso en non è collegato (con il chip vale 1, tirato su).
module tb;
  reg clk = 0;
  reg [7:0] d = 8'h20;
  wire [7:0] q;
  ud dut (.clk(clk), .d(d), .q(q));
  always #5 clk = ~clk;
  always @(negedge clk) d <= d + 8'd3;
  initial begin
    #120 $display("tb_ud: d %h q %h", d, q);
    $finish;
  end
endmodule
