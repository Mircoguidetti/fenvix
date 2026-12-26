module p54(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!($signed((i[1:0] * 5)) <= $signed(4'd8))) v[j +: 3] <= ~d; else if (!((i[3:1] ^ 3'd4) <= $signed(4'd2))) v[4] <= ({i[0],i[1]} ^ 3); end
  always @(posedge clk) begin if (((6'd14 != $signed((i - 3'd7))) || (({i[0],i[1]} >= 3) || ((j - i[1:0]) < $signed(4'd9))))) v[j +: 3] <= ~d; if (((i[1:0] <= 6'd12) || (2 == (i / 3)))) v[i[1:0]] <= (i[1:0] + 3'd6); end
  always @(posedge clk) begin if (((i + k) < 15)) v[i[1:0]] <= e; else if ((((i ^ i) != 6'd6) || ($signed(4'd5) >= i))) v[i] <= d; else if ((((k >> 2) <= 6'd11) || (($signed(4'd15) > $signed(i[3:1])) || ($signed(i) <= $signed(4'd4))))) v[j[1:0]] <= e; end
  logic [3:0] m [5]; always @(posedge clk) begin if (((i >> 1) == $signed(4'd0))) m[i] <= d; else if ((($signed(i[3:1]) != 12) || ($signed(i[3:1]) != $signed(4'd13)))) m[(k | 2)] <= ~d; q <= m[j]; end
endmodule
