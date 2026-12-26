module p116(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((~i) >= 5'd12)) v[{i, 1'b1, i}] <= ~d; end
  always @(posedge clk) begin if ((!(k != 5'd3) || (((i - i[2:1]) >= $signed(4'd0)) || ({i, k} > 5'd7)))) v[i] <= d; end
  always @(posedge clk) begin if (({2{{i[0],i[1]}}} < 5'd13)) v[i] <= d; if (((((~i) != 5'd14) && (5 > ({i[0],i[1]} * 4))) && ((9 == $signed({i[2:1], 1'b1, i[2:1]})) && ($signed((i[2:1] % 4)) <= $signed(4'd12))))) v[11] <= e; if ((({i[0],i[1]} & 3'd1) < 4)) v[j +: 2] <= (j - 4); end
  logic [3:0] m [8]; always @(posedge clk) begin if ((5'd8 <= i)) m[i] <= d; if ((i[2:1] < $signed(4'd9))) m[(i - j)] <= ~d; q <= m[j]; end
endmodule
