module e3(input clk, input [7:0] a, input [2:0] b, output reg [7:0] y, output reg [7:0] z);
  reg [7:0] m[8];
  always_comb begin int i; i = b;
    for (int k=0;k<8;k++) m[k]=0;
    m[i++] = i[7:0] + a;
    y = m[b] + i[7:0]; z = i++ + ++i;
  end
endmodule
