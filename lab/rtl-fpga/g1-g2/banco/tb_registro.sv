// Banco di G1 per chip/registro_fisso.v: scrive 01 e poi 04 all'indirizzo del registro (con 04 nessuna voce del case vale).
module tb;
  reg clk = 0, rst = 1, we = 0;
  reg [31:0] addr = 0;
  reg [7:0] wdata = 0;
  wire [7:0] q;
  rb dut (.clk(clk), .rst(rst), .we(we), .addr(addr), .wdata(wdata), .q(q));
  always #5 clk = ~clk;
  initial begin
    @(negedge clk) rst = 0;
    @(negedge clk) begin we = 1; addr = 32'h4000_0010; wdata = 8'h01; end
    @(negedge clk) $display("tb_rb: dopo la scrittura di 01 q %h", q);
    @(negedge clk) begin we = 1; addr = 32'h4000_0010; wdata = 8'h04; end
    @(negedge clk) $display("tb_rb: dopo la scrittura di 04 q %h", q);
    $finish;
  end
endmodule
