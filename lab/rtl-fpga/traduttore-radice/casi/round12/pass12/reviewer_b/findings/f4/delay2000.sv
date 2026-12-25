// the ratio of two signals, each one after a delay line of 2000 registers
module delay2000(input clk, input [7:0] x, y, output reg [7:0] q);
  reg [7:0] a [0:1999], b [0:1999]; integer i;
  always @(posedge clk) begin
    a[0] <= x; b[0] <= y;
    for (i = 1; i < 2000; i = i + 1) begin a[i] <= a[i-1]; b[i] <= b[i-1]; end
    q <= a[1999] / b[1999];
  end
endmodule
