module p191(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!(i[1:0] < 6'd11)) v[i[1:0]] <= ~d; else if (((5 < {j, 1'b1, j}) || (6'd0 == (i[3:1] - 4)))) v[i] <= e; else if ((i[1:0] < 6'd0)) v[4] <= ~d; end
  always @(posedge clk) begin if (!($signed({i[0],i[1]}) != $signed(4'd12))) v[j] <= e; if ((($signed(j) != 3) || (($signed($signed(i)) == $signed(4'd9)) && (9 <= i[3:1])))) v[0] <= ~d; if (($signed(i) < 6'd15)) v[j] <= e; end
  always @(posedge clk) begin if (((i & i) != 6'd7)) v[6] <= ~d; else if (((($signed((~i)) >= $signed(4'd6)) || ((~i) == $signed(4'd11))) && ({2{{i[0],i[1]}}} != 9))) v[j] <= (k / 3); end
  logic [3:0] m [8]; always @(posedge clk) begin if (((i[3:1] << 0) > 6'd7)) m[i] <= d; else if ((($signed($signed(k)) < 6'd4) || (i[3:1] < $signed(4'd14)))) m[(j - i)] <= ~d; q <= m[j]; end
endmodule
