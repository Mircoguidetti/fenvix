module t2(input clk, input [3:0] a, b, input x, z, output logic [3:0] y, w);
  logic [3:0] m [0:1]; always_latch begin if (x) m[0] = a; y = m[0]; if (z) m[0] = b; w = m[0]; end
endmodule
