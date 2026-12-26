module p81(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((i != 6'd0) && (i[3:1] >= 9))) v[i[1:0]] <= d; if ((($signed(j) <= 5) || (i > 6'd14))) v[5] <= ~d; if (($signed(i[1:0]) == 13)) v[i +: 2] <= ~d; end
  always @(posedge clk) begin if ((($signed(4'd0) != $signed(((i[1:0] >= 6'd10) ? {i[0],i[1]} : j))) && (({i[0],i[1]} / 5) < $signed(4'd4)))) v[i[1:0]] <= ~d; end
  always @(posedge clk) begin if (((((~{i[0],i[1]}) != 5) && (i[3:1] >= 6'd11)) || ({i, i[3:1]} != 6'd9))) v[(i[1:0] >> 0)] <= ({i[0],i[1]} & 3); if ((((1 != $signed(j)) && ($signed(i) > $signed(4'd7))) && (((i | {i[0],i[1]}) <= 6'd10) || ($signed(4'd14) < $signed({i[0],i[1]}))))) v[0] <= (i[3:1] * 3); if (((({i[0],i[1]} << 0) > 6'd11) && ($signed(i[3:1]) > 0))) v[i] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (($signed((i[1:0] * 2)) == 6'd2)) m[j] <= d; else if ((((i[3:1] >> 0) >= 6'd13) && ((i + i) == 6'd12))) m[(i[3:1] + 4)] <= ~d; q <= m[j]; end
endmodule
