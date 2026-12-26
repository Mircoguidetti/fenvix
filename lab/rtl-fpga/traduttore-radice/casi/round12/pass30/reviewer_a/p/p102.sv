module p102(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((i[1:0] | 3'd5) == $signed(4'd7))) v[i +: 3] <= d; if (({i[0],i[1]} > 3)) v[2] <= d; if ((6'd12 < (k + i[3:1]))) v[j[1:0]] <= e; end
  always @(posedge clk) begin if ((((j % 2) >= $signed(4'd9)) || (({j, k} > $signed(4'd7)) || ($signed(4'd7) == {i[0],i[1]})))) v[3] <= (i[1:0] + 3'd1); end
  logic [3:0] m [8]; always @(posedge clk) begin if (($signed(4'd9) != (k ^ k))) m[i] <= d; else if ((i != 6'd14)) m[(i[3:1] / 4)] <= ~d; q <= m[j]; end
endmodule
