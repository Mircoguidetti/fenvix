module sh3(input clk, input [7:0] a, output reg [7:0] q); integer i;
  always @(posedge clk) for (i=0;i<8;i=i+1) q[i] <= a[i] ^ (^q);
endmodule
