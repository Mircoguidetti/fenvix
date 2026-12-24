//C clk=2
module q_arr_nba(input clk, input rst_n, input [2:0] i, input [7:0] d, input en, output [7:0] q, output [7:0] z); reg [7:0] m [0:99], n [0:99]; always @* begin n = m; if (en) n[i] = d; end always @(posedge clk or negedge rst_n) if (!rst_n) for (int k = 0; k < 100; k++) m[k] <= k; else begin m <= n; m[5] <= d; if (d[0]) m[i] <= 8'hee; end assign q = m[i]; assign z = m[99]; endmodule
