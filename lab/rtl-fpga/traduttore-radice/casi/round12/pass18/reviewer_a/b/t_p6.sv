module t_p6(input clk, input signed [7:0] x, y, input u, output [31:0] q);
  assign q = (u ? x**2 : 32'sd5) + 32'd1;
endmodule
