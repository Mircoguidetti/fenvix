module p121(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((i[2:1] != 5)) v[i +: 3] <= (k ^ 6); if ((($signed({i[0],i[1]}) <= 5'd11) && ((i * 6) > 15))) v[4] <= e; end
  always @(posedge clk) begin if ((($signed((i + 6)) <= $signed(4'd7)) && ($signed((~i[1:0])) <= $signed(4'd0)))) v[j] <= (i / 7); else if ((($signed($signed({i[0],i[1]})) <= 5'd7) || !(i >= 8))) v[i +: 2] <= ~d; end
  always @(posedge clk) begin if (!(((5'd7 > i) ? i[1:0] : i) == $signed(4'd3))) v[i +: 2] <= ({i[0],i[1]} << 0); if (((({2{i[2:1]}} == 11) || ($signed((i & i[1:0])) > $signed(4'd8))) && (i < 5'd0))) v[j +: 2] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (!((j + i) == 12)) m[i] <= d; else if ((((i + 3'd2) >= 5'd10) || ($signed((k / 2)) > 5'd15))) m[(k / 7)] <= ~d; q <= m[j]; end
endmodule
