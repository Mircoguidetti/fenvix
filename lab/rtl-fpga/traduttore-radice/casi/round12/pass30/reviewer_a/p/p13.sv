module p13(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (($signed({i[0],i[1]}) != $signed(4'd7))) v[j +: 2] <= (i >> 1); else if ((!($signed(j) != 5) || ((i == 7) && (i[3:1] == 11)))) v[i +: 3] <= (k / 2); else if ((!(i == 8) && ((i == 2) && (5 >= {i[0],i[1]})))) v[4] <= e; end
  always @(posedge clk) begin if (((({2{i}} <= $signed(4'd4)) && ($signed($signed(k)) == $signed(4'd5))) && !({2{{i[0],i[1]}}} <= $signed(4'd12)))) v[i[1:0]] <= (~i); else if ((($signed(4'd6) > j) && (6'd2 < (i[1:0] & 2)))) v[j] <= d; end
  always @(posedge clk) begin if (($signed((j / 3)) >= 6'd14)) v[j +: 3] <= ~d; if ((((k > 9) || ($signed(4'd7) > j)) || (($signed((i[1:0] << 0)) > 6'd0) && (6 <= {i[0],i[1]})))) v[7] <= (~i[3:1]); end
  logic [3:0] m [8]; always @(posedge clk) begin if ((i <= $signed(4'd5))) m[j] <= d; else if (({i[0],i[1]} != 0)) m[(k * 3)] <= ~d; q <= m[j]; end
endmodule
