//C clk=2
module tadd #(parameter N = 8, W = 8)(input [N*W-1:0] d, output [W+$clog2(N)-1:0] s);
  generate if (N == 1) begin : l assign s = d; end else begin : b
    localparam H = N / 2; wire [W+$clog2(H)-1:0] x; wire [W+$clog2(N-H)-1:0] y;
    tadd #(H, W) u0(d[H*W-1:0], x); tadd #(N-H, W) u1(d[N*W-1:H*W], y); assign s = x + y; end endgenerate
endmodule
module tree_add(input clk, input [55:0] d, output reg [10:0] s, output [10:0] chk);
  wire [10:0] t; tadd #(7, 8) u(d, t); always @(posedge clk) s <= t;
  reg [10:0] k; integer i; always @* begin k = 0; for (i = 0; i < 7; i = i + 1) k = k + d[8*i +: 8]; end assign chk = k - t;
endmodule
