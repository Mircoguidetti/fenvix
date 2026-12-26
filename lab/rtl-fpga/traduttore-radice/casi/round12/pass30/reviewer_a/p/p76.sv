module p76(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (($signed(i[1:0]) >= 6'd9)) v[j +: 3] <= ~d; end
  always @(posedge clk) begin if (({i, 1'b1, i} > $signed(4'd1))) v[j +: 2] <= d; else if ((!(({i[0],i[1]} << 0) >= $signed(4'd1)) || (($signed(j) >= 8) || ({i[0],i[1]} < 1)))) v[1] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (!(({i, i} != 14) || ((({i, j} <= 13) ? j : i) > 7))) m[j] <= d; if (($signed(4'd7) < i[3:1])) m[{i[1:0], 1'b0, i[1:0]}] <= ~d; q <= m[j]; end
endmodule
