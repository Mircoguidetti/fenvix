localparam int LAST = 3;
module t(input [7:0] a, output [7:0] y, z);
  localparam int W = 2;
  if (1) begin : lane
    wire [7:0] low = a & ((1 << W) - 1);    // the W above: 2
    localparam int W = 5;
    assign y = low;
  end
  assign z = a + LAST;    // 3
  localparam int LAST = 9;
endmodule
