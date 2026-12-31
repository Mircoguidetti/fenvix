module t(input clk, input [7:0] a, output logic [7:0] y);
 always_latch begin if (clk) y <= a; end
endmodule
