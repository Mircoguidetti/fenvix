// the ratio of two signals, each one after a delay line of 3000 registers
module delay3000(input clk, input [7:0] x, y, output reg [7:0] q);
  reg [7:0] a [0:2999], b [0:2999]; integer i;
  always @(posedge clk) begin
    a[0] <= x; b[0] <= y;
    for (i = 1; i < 3000; i = i + 1) begin a[i] <= a[i-1]; b[i] <= b[i-1]; end
    q <= a[2999] / b[2999];
  end
endmodule
