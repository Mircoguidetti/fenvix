module p114(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((11 < (i - i[2:1]))) v[5] <= ~d; if ((((({i[0],i[1]} % 5) == 1) || (k == 0)) && (i > 3))) v[j[1:0]] <= e; if (((k - i) < 9)) v[4] <= (k / 2); end
  always @(posedge clk) begin if (!(($signed(i) < 5'd11) || ((j + 6) <= $signed(4'd4)))) v[6] <= (i[2:1] / 7); if (($signed((({2{{i[0],i[1]}}} < $signed(4'd5)) ? i[2:1] : {i[0],i[1]})) != 0)) v[j[1:0]] <= (i << 0); if (!((i[2:1] | 3'd7) <= 5'd9)) v[(i[1:0] * 5)] <= ~d; end
  logic [3:0] m [5]; always @(posedge clk) begin if ((!(j <= 4) && (((j <= $signed(4'd4)) ? j : i) >= $signed(4'd14)))) m[i] <= d; else if ((({i[0],i[1]} + 3'd1) > 8)) m[(k * 7)] <= ~d; q <= m[j]; end
endmodule
