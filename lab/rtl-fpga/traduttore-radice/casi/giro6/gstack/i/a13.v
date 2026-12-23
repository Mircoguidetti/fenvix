module a13(input clk, input [5:0] i, input [15:0] v, output z, output [3:0] y);
  assign z = v[i]; assign y = v[i +: 4];
  reg q; always @(posedge clk) q <= z;
endmodule
