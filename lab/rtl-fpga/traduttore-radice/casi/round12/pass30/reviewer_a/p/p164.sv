module p164(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!((6'd14 < (k + k)) || ((i[3:1] & 3'd7) > 6'd10))) v[(j ^ 2)] <= e; else if (!(($signed((i | 4)) < 6'd10) || ($signed(4'd15) < {i[0],i[1]}))) v[i +: 3] <= (i[1:0] >> 0); end
  always @(posedge clk) begin if (($signed({i[0],i[1]}) >= 15)) v[i +: 2] <= d; else if ((((k << 1) != 14) || ($signed(i) != 9))) v[i[1:0]] <= (k >> 1); else if (((({j, k} < 6'd7) || ($signed(4'd11) <= $signed((k / 2)))) && (($signed(i) < 6) || (i[1:0] != 6'd3)))) v[i] <= e; end
  logic [3:0] m [8]; always @(posedge clk) begin if (((((i[1:0] ^ 7) == 0) && (6'd5 <= $signed((i - 1)))) || (k >= $signed(4'd3)))) m[j] <= d; else if ((((k | 3'd7) <= $signed(4'd9)) || ($signed(i) < $signed(4'd5)))) m[{2{i}}] <= ~d; q <= m[j]; end
endmodule
