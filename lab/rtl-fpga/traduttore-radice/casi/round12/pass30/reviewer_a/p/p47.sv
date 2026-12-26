module p47(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!(((k - 6) > $signed(4'd1)) || (i > 1))) v[i] <= ~d; else if (({k, 1'b1, k} == 5'd9)) v[i[1:0]] <= ~d; else if (((($signed((~i[1:0])) < 5'd2) || ({i[0],i[1]} >= 5'd12)) && !($signed(i[2:1]) <= $signed(4'd12)))) v[8] <= e; end
  always @(posedge clk) begin if (((i >> 1) != $signed(4'd8))) v[j[1:0]] <= ~d; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((($signed((i ^ 3'd4)) <= 5'd5) && (($signed({2{j}}) == 5'd14) || (i != $signed(4'd14))))) m[i] <= d; else if ((k <= 5'd5)) m[(k | 3'd7)] <= ~d; q <= m[j]; end
endmodule
