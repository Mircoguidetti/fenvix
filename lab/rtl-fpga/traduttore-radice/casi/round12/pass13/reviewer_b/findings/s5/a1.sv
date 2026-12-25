module a1(input clk, rst, input [7:0] a, b, output logic [3:0] q, output logic [7:0] r, output [7:0] o); logic [7:0] m [2][3]; logic [7:0] n [2][3]; logic [1:0] c;
 always_ff @(posedge clk) begin {q, r[3:0]} <= a + b; {r[7:4], c} <= {c, a[3:0]}; if (rst) m <= '{default:'{default:8'd3}}; else begin m[a[0]][b[1:0]] <= a; n <= m; end end assign o = n[b[0]][c]; endmodule
