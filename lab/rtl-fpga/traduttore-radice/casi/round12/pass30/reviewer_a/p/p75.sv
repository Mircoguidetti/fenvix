module p75(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((~{i[0],i[1]}) < $signed(4'd13))) v[i +: 3] <= d; end
  always @(posedge clk) begin if (((((i[3:1] | i) != 11) || ((k << 1) > 6'd4)) || ((j + i) > $signed(4'd6)))) v[j +: 2] <= (j >> 2); else if (((($signed((i[3:1] + i[1:0])) < 6'd10) || (({i[0],i[1]} << 2) == $signed(4'd11))) && (({k, 1'b1, k} <= 6) || ((i[3:1] ^ 7) > 6'd11)))) v[j] <= (i[1:0] % 5); else if (!(({i[0],i[1]} != 1) && ((~{i[0],i[1]}) == $signed(4'd2)))) v[j[1:0]] <= ~d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (($signed(k) < $signed(4'd7))) m[j] <= d; else if ((($signed(i[1:0]) <= $signed(4'd10)) || ((k & 7) > $signed(4'd5)))) m[{{i[0],i[1]}, j}] <= ~d; q <= m[j]; end
endmodule
