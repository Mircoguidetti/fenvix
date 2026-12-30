// indexes with a sign, out of range, narrow counters, all with a value that the standard defines
module q01(input clk, input signed [2:0] n, input [2:0] u, input [7:0] d, input signed [7:0] e, output reg [7:0] a, b, c, output [7:0] f, g, h, output [3:0] k, output [15:0] m, o, output p);
  reg [7:0] t [0:7]; reg [7:-8] v; reg [0:7] w; integer i; reg [1:0] j;
  always @(posedge clk) begin if (n >= 0) t[n] <= d; v[n] <= d[0]; if (u > 0) v[u - 4 +: 2] <= d[2:1]; w[u] <= d[3]; a <= t[u]; b <= v[7:0] ^ v[-1:-8]; c <= w; end
  assign f = e / 3, g = e % -3, h = -e >>> 1; reg [3:0] kk; always @* begin kk = 0; for (i = 7; i >= 0; i = i - 1) if (d[i]) kk = kk + 1; j = 0; repeat (5) j = j + 1; kk = kk + j; end assign k = kk;
  assign m = {e, 1'b0} + e, o = $signed(d) * e + 16'd1, p = e > u;
endmodule
