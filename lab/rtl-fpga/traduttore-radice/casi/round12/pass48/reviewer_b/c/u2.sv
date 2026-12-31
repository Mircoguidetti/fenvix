// divider restoring, with valid pipeline by generate, signed variants
module t(input clk, input v, input sg, input [7:0] n, d, output ov, output [7:0] q, r, output [7:0] q2, r2, output reg signed [7:0] qs, rs);
  wire [7:0] na = sg & n[7] ? -n : n, da = sg & d[7] ? -d : d; reg [8:0] pv; reg [8:0] sq, sr; reg [15:0] a [0:8]; reg [7:0] dd [0:8];
  always @* begin a[0] = {8'h0, na}; dd[0] = da; pv[0] = v; sq[0] = sg & (n[7]^d[7]) & |d; sr[0] = sg & n[7]; end
  genvar i; generate for (i=0;i<8;i=i+1) begin : st wire [8:0] s = a[i][15:7] - {1'b0,dd[i]}; always @(posedge clk) begin a[i+1] <= s[8] ? {a[i][14:0],1'b0} : {s[7:0],a[i][6:0],1'b1}; dd[i+1] <= dd[i]; pv[i+1] <= pv[i]; sq[i+1]<=sq[i]; sr[i+1]<=sr[i]; end end endgenerate
  assign ov = pv[8], q = sq[8] ? -a[8][7:0] : a[8][7:0], r = sr[8] ? -a[8][15:8] : a[8][15:8];
  assign q2 = d==0 ? 8'hff : n/d, r2 = d==0 ? n : n%d;
  always @(posedge clk) if (d==0) begin qs <= -1; rs <= n; end else if (n==8'h80 && d==8'hff) begin qs <= n; rs<=0; end else begin qs <= $signed(n)/$signed(d); rs <= $signed(n)%$signed(d); end
endmodule
