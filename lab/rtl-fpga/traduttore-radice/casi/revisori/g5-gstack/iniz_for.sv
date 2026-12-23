module q(input clk, input [3:0] d, output [7:0] o);
  reg [7:0] a; integer i;
  initial for (i=0;i<8;i=i+1) a[i] = i[0];
  always @(posedge clk) if (d[0]) a <= {a[3:0], d};
  assign o = a;
endmodule
