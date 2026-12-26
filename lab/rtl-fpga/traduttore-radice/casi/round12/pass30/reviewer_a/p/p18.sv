module p18(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((((i[1:0] | 3'd4) == 5'd11) || ((i[1:0] & 7) == 4)) && (($signed({i[0],i[1]}) > 11) && ($signed(4'd1) >= {i[2:1], 1'b1, i[2:1]})))) v[5] <= ~d; else if (((($signed(i) == 9) && (i != 10)) || (5'd13 == (($signed((i >> 0)) == $signed(4'd1)) ? k : i[2:1])))) v[i[1:0]] <= d; end
  always @(posedge clk) begin if ((({i[0],i[1]} & 3) <= 12)) v[i +: 3] <= $signed(i); else if (({2{i}} < 5'd8)) v[j[1:0]] <= ~d; else if ((((({i[0],i[1]} << 2) >= 4) && (i[1:0] >= 4)) || (8 != (j % 5)))) v[i] <= ~d; end
  always @(posedge clk) begin if ((k == $signed(4'd6))) v[(($signed($signed(i)) == $signed(4'd5)) ? i[2:1] : i)] <= ~d; else if (((((i[2:1] != 9) ? i : i) <= $signed(4'd10)) && (5'd1 == i))) v[j] <= ~d; end
  logic [3:0] m [5]; always @(posedge clk) begin if ((11 > $signed(i))) m[i] <= d; else if (({i[0],i[1]} != 5'd14)) m[(j >> 2)] <= ~d; q <= m[j]; end
endmodule
