module t(input clk, input e, input [3:0] a, input [3:0] b, output [3:0] w);
  reg [3:0] m [0:3]; always_latch if (e) m[a[2:1]][1:0] = b[1:0]; assign w = {2'b0, m[a[2:1]][1:0]};
endmodule
