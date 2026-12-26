module p62(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((($signed(i[2:1]) != 5'd5) || !(({i[0],i[1]} | 6) == 5'd9))) v[1] <= (i[1:0] << 2); else if ((!($signed(i[2:1]) <= 5'd8) || ((i > 12) && (5'd9 <= (j >> 0))))) v[1] <= ({i[0],i[1]} >> 0); end
  always @(posedge clk) begin if (({i[2:1], 1'b1, i[2:1]} < 5'd6)) v[i] <= e; else if ((j == 5'd10)) v[3] <= d; else if (((7 != ((i[2:1] <= 5'd11) ? i[2:1] : i)) && (i[1:0] >= 5'd1))) v[i[1:0]] <= (i[1:0] & 3'd7); end
  logic [3:0] m [8]; always @(posedge clk) begin if ((((5'd7 >= (k % 7)) && ($signed((k * 2)) <= 5'd6)) || (($signed(k) != $signed(4'd11)) || ({2{k}} == $signed(4'd4))))) m[j] <= d; if ((({j, i} == 5'd11) && ($signed(4'd11) != $signed(({i[0],i[1]} | 6))))) m[{i[1:0], 1'b1, i[1:0]}] <= ~d; q <= m[j]; end
endmodule
