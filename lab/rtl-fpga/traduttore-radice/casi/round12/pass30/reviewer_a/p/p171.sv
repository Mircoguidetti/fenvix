module p171(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((i[1:0] | 3'd3) < 6'd2)) v[13] <= e; else if ((((i[3:1] == $signed(4'd2)) || (i[1:0] < 6'd4)) && ($signed((i | 3'd2)) <= $signed(4'd12)))) v[j[1:0]] <= ~d; else if ((!((i[3:1] >> 2) >= 2) && (($signed({i[0],i[1]}) >= $signed(4'd14)) && ($signed((k * 1)) > 6'd8)))) v[i[1:0]] <= e; end
  always @(posedge clk) begin if (((i[1:0] * 4) > 8)) v[i] <= {j, 1'b1, j}; else if ((($signed((j % 2)) <= 6'd12) || ((j ^ k) == 6'd12))) v[j] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((((({i[0],i[1]} + 2) > 13) && ($signed(i[3:1]) > 10)) && ({i[0],i[1]} < $signed(4'd10)))) m[j] <= d; if (((i / 1) >= 14)) m[(i[3:1] * 3)] <= ~d; q <= m[j]; end
endmodule
