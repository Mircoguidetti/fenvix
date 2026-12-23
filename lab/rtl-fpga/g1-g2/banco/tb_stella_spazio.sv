// Banco di G1 per chip/stella_spazio.v: scrive i due registri a indirizzi fissi e li legge.
module tb;
  reg clk = 0, rst = 1, we = 0;
  reg [31:0] addr = 0;
  reg [7:0] wdata = 0;
  wire [7:0] q, p;
  rc dut (.clk(clk), .rst(rst), .we(we), .addr(addr), .wdata(wdata), .q(q), .p(p));
  always #5 clk = ~clk;
  initial begin
    @(negedge clk) rst = 0;
    @(negedge clk) begin we = 1; addr = 32'h4000_0010; wdata = 8'h5a; end
    @(negedge clk) begin we = 1; addr = 32'h4000_0014; wdata = 8'h3c; end
    @(negedge clk) begin we = 0; $display("tb_rc: q %h p %h", q, p); end
    $finish;
  end
endmodule
