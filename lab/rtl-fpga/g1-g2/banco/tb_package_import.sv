// bench that uses the chip's package through a wildcard import, and has its own K in the compilation unit
localparam logic [7:0] K = 8'd9;
module tb;
  import cfg_pkg::*;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  pk dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_pk: q %h K %h", q, K);
    $finish;
  end
endmodule
