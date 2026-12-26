module p165(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((((($signed(k) <= $signed(4'd5)) ? i[2:1] : i[1:0]) >= 5'd0) && (j >= 0)) || ((k / 6) <= 11))) v[j[1:0]] <= (i | 3'd4); if (($signed((i[1:0] / 6)) < 5'd15)) v[5] <= $signed(i); end
  always @(posedge clk) begin if (((((i >> 0) < 5'd7) || (i >= 11)) && ((j == 5'd13) || (j < $signed(4'd0))))) v[3] <= (({i[0],i[1]} != $signed(4'd15)) ? i[2:1] : i[2:1]); end
  always @(posedge clk) begin if (((i != 5'd3) || ({2{{i[0],i[1]}}} <= $signed(4'd13)))) v[5] <= e; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((($signed(k) == $signed(4'd0)) && ((k & 7) > $signed(4'd9)))) m[j] <= d; else if (!(4 < {2{i[1:0]}})) m[{i, 1'b0, i}] <= ~d; q <= m[j]; end
endmodule
