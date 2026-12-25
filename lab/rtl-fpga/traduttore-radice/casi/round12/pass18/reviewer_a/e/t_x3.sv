module t_x3(input clk, input [3:0] a, b, output reg [7:0] y, z, q, w);
  reg [3:0] t; always @(posedge clk) begin y = 0; t = a; while (t + b) begin t = t + 1; y = y + 1; if (y > 20) t = -b; end z <= $clog2(a+b); q <= $countones(a+b); w <= {4{a+b}}; end
endmodule
