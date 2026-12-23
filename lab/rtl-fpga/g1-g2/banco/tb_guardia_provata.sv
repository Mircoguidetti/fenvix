// banco di chip/guardia_provata
module tb;
  reg clk = 0; reg [7:0] d = `GU_BASE; wire [7:0] q;
  gu dut(.clk(clk), .d(d), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_gu: q %h", q);
    $finish;
  end
endmodule
