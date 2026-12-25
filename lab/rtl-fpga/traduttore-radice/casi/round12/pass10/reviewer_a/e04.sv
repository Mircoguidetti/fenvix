// divider step by step, booth, barrel, signed mix, wide
module e04(input clk, rst, st, input [31:0] a, b, output reg [31:0] q, r, output reg dn, output signed [63:0] bo, output [95:0] rot, input [6:0] s, input [95:0] w, output [31:0] sr, output signed [16:0] mx);
  reg [5:0] k; reg [63:0] acc; reg [31:0] bb; wire [32:0] t = {1'b0, acc[62:31]} - {1'b0, bb};
  always @(posedge clk) if (rst) begin k <= 0; dn <= 0; acc <= 0; end else if (st) begin acc <= {32'b0, a}; bb <= b; k <= 32; dn <= 0; end
    else if (k != 0) begin k <= k - 1; acc <= t[32] ? {acc[62:0], 1'b0} : {t[31:0], acc[30:0], 1'b1}; if (k == 1) dn <= 1; end else begin {r, q} <= acc; dn <= 0; end
  assign bo = $signed(a) * $signed({{32{b[31]}}, b}); assign rot = (w << s) | (w >> (7'd96 - s)); assign sr = $signed(a) >>> s[4:0]; assign mx = $signed(a[15:0]) - $signed(b[15:0]) + $signed({1'b0, s});
endmodule
