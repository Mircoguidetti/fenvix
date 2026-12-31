//TOP t
module t(input clk, input [1:0] s, u, input g, input [31:0] a, b, output logic [127:0] y); struct packed {logic [3:0][31:0] d; logic [7:0] t;} m [2]; always_ff @(posedge clk) begin if (g) m[0].d[s] <= a; m[0].d[u][15:0] <= b[15:0]; m[1] <= m[0]; m[s[1]].t[{s[0],2'b0} +: 4] <= a[3:0]; end assign y = m[0].d ^ {16{m[1].t}} ^ m[1].d; endmodule
