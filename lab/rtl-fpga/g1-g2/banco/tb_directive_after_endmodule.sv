// a bench module after the chip, with a 1-bit input left unconnected
module tb_sub(input a, output [7:0] y);
  assign y = {7'd0, a};
endmodule
module tb;
  reg clk = 0; wire [7:0] q, y;
  tb_sub s(.y(y));
  ud dut(.clk(clk), .d(y), .q(q));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_ud: y %h q %h", y, q);
    $finish;
  end
endmodule
