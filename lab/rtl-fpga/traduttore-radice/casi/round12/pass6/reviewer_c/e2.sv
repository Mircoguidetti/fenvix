module e2(input clk, input [7:0] a, input [2:0] b, output reg [7:0] y, output reg [7:0] z);
  always @(posedge clk) begin int i; i = b;
    y <= a[i++] + i;
    z <= {4'(i), 4'(i++)};
  end
endmodule
