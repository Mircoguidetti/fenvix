module p125(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((j != 4)) v[i[1:0]] <= d; else if (($signed(i[2:1]) == 15)) v[j[1:0]] <= e; end
  always @(posedge clk) begin if (((($signed(i[2:1]) >= 7) && ($signed(i) <= 5'd12)) || (((~i) > $signed(4'd1)) && ((k >> 0) > 5'd3)))) v[j +: 3] <= e; end
  always @(posedge clk) begin if (({i[0],i[1]} >= 6)) v[1] <= ~d; else if ((($signed(i) != 8) || ((((i[1:0] == 12) ? j : i[2:1]) < 5'd6) && (({i[0],i[1]} % 4) < 5)))) v[i +: 2] <= $signed({i[0],i[1]}); else if (((($signed((i | {i[0],i[1]})) != $signed(4'd4)) || ((k / 6) < 5'd14)) && ($signed(4'd4) >= {{i[0],i[1]}, 1'b0, {i[0],i[1]}}))) v[j] <= d; end
  logic [3:0] m [5]; always @(posedge clk) begin if (!!($signed(i[2:1]) > $signed(4'd15))) m[j] <= d; if (({2{i[1:0]}} > 9)) m[(i - 3'd4)] <= ~d; q <= m[j]; end
endmodule
