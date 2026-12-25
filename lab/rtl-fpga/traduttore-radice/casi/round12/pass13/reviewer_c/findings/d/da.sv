module da(input clk, input [3:0] a, output [3:0] y, output [3:0] z);
  bufif1 b0(y[0], a[0], a[1]); assign y[3:1] = 0;
  assign z = 4'bz01z;
endmodule
