// bench after the chip: a helper module with an input left unconnected
module helper(input a, output y);
  assign y = a;
endmodule
module tb;
  reg clk = 0; reg [7:0] d = 8'h40; wire [7:0] q; wire y;
  ud5 dut(.clk(clk), .d(d), .q(q));
  helper h(.a(), .y(y));
  initial begin
    repeat (3) begin #5 clk = 1; #5 clk = 0; end
    $display("tb_ud5: q %h y %b", q, y);
    $finish;
  end
endmodule
