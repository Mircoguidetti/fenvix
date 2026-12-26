module p113(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!((j > 6'd9) || ((i[3:1] - 3'd2) != 7))) v[i +: 2] <= $signed(i[1:0]); else if (($signed(i) >= 6)) v[j +: 3] <= d; end
  always @(posedge clk) begin if (((((i[3:1] + 1) < $signed(4'd8)) || ({i[1:0], {i[0],i[1]}} >= 6'd2)) && !(6'd11 <= $signed({i, k})))) v[2] <= ~d; if (($signed((i - 3'd5)) >= $signed(4'd10))) v[j[1:0]] <= d; if ((($signed({{i[0],i[1]}, j}) >= 6'd14) && !(5 != (i[1:0] % 4)))) v[i] <= e; end
  logic [3:0] m [5]; always @(posedge clk) begin if (((i[3:1] >> 0) == 6'd13)) m[j] <= d; if ((($signed({i[3:1], 1'b0, i[3:1]}) <= $signed(4'd5)) && (({i[0],i[1]} << 2) != 6'd13))) m[({i[0],i[1]} - 3'd2)] <= ~d; q <= m[j]; end
endmodule
