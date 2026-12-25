module t_x1(input clk, input [3:0] a, b, input [31:0] v, input w, output reg [7:0] y, z, q, output [31:0] h);
  reg [7:0] m [0:31]; integer i; initial for (i = 0; i < 32; i = i + 1) m[i] = i;
  always @(posedge clk) begin if (w) m[a+b] <= v; y <= m[a+b]; z <= v[a+b]; q <= v[a+b +: 4]; end assign h = v << (a+b);
endmodule
