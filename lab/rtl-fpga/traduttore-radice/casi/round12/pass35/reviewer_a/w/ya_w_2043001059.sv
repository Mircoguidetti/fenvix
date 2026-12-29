//C clk=2
module case_2043001059(input clk, input t, input [1:0] i, input [5:0] s, input [32:0] a, input [63:0] b, input signed [127:0] c, output reg [32:0] q0, output reg signed [63:0] q1, output reg [127:0] q2, output [127:0] y, output reg [63:0] z);
  struct packed {logic [0:0] x; logic signed [99:0] y;} rec; reg [63:0] m [0:3];
  function automatic signed [63:0] f(input signed [63:0] u, input [64:0] v); reg [64:0] w; begin w = v ^ u; if (u[0]) w = {w[31:0], w[64:32]} + u; f = {w, u}; end endfunction
  always_comb begin rec = (((^c) ? q2 : rec.x) - (q2[60:3] + (b >> s))); if ((q1[4:1] == c)) rec.y = b ^ q1; end
  always @(posedge clk) begin : p reg [32:0] tmp; tmp = ((q1 * m[i]) >> s); q0 <= ((q2 | b) >> s); if ((^m[i])) q1 <= tmp ^ m[i]; else q1[62:3] <= tmp; q2 <= q2[s +: 6]; m[i] <= tmp; end
  assign y = ((|m[i]) ? (((a[31:20] == 0) ? a : c) + (8'h1 ^ c)) : m[i]); always_comb begin z = (c >> s); if (t) z[6 +: 7] = (b >> s); end endmodule
