// bench that uses a constant of the chip's package explicitly
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q;
  pk dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_pk2: q %h expected %h", q, d + cfg_pkg::K);
    $finish;
  end
endmodule
