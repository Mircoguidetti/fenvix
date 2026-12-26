module p63(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!(({i[0],i[1]} > $signed(4'd2)) && (j == 7))) v[i] <= e; else if ((((k + i[3:1]) >= $signed(4'd2)) || ((6'd2 > (k - 4)) && (({i[0],i[1]} | i[1:0]) == 2)))) v[j +: 3] <= d; end
  always @(posedge clk) begin if (((k * 2) > 6'd1)) v[j] <= {2{i[3:1]}}; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((((k % 6) <= $signed(4'd7)) || (((($signed((({i[1:0], i} < 6'd14) ? j : k)) > $signed(4'd13)) ? i[3:1] : {i[0],i[1]}) >= 6'd10) || (j < $signed(4'd11))))) m[i] <= d; else if ((($signed({i[3:1], 1'b1, i[3:1]}) != 4) || (5 <= $signed({i[0],i[1]})))) m[({i[0],i[1]} + i[3:1])] <= ~d; q <= m[j]; end
endmodule
