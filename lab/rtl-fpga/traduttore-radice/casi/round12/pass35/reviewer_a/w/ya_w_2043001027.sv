//C clk=2
module case_2043001027(input clk, input t, input [1:0] i, input [5:0] s, input signed [30:0] a, input [99:0] b, input [39:0] c, output reg [30:0] q0, output reg [99:0] q1, output reg [39:0] q2, output [39:0] y, output reg [99:0] z);
  struct packed {logic [29:0] x; logic signed [33:0] y;} rec; reg [99:0] m [0:3];
  function automatic [39:0] f(input signed [99:0] u, input [89:0] v); reg [89:0] w; begin w = v ^ u; if (u[0]) w = {w[44:0], w[89:45]} + u; f = w >>> 3; end endfunction
  always_comb begin rec = ((rec.y + 70'h1) >>> s); if (t) rec.y = -c; end
  always @(posedge clk) begin : p reg signed [99:0] tmp; tmp = ((5'h1 - b) >> s); q0 <= {q2[1:1], q2}; if ((q0 == 0)) q1 <= tmp - a; else q1[99:2] <= tmp; q2 <= {((q2 - b) + f(5'sh1, c)), a}; if (s < 100) m[i][s] <= t; end
  assign y = ($signed(q2) << s); always_comb begin z = (t ? $signed(33'h1) : ~q1[28:26]); if (t) z[31 +: 13] = a[10:3]; end endmodule
