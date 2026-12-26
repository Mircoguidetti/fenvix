module p29(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((!((i + 7) != $signed(4'd9)) && ($signed((j & i)) <= 6))) v[i +: 3] <= d; else if (((i[3:1] % 3) > 7)) v[i[1:0]] <= (j * 7); else if (((i[3:1] / 5) > $signed(4'd8))) v[4] <= ~d; end
  always @(posedge clk) begin if ((((j | 3'd5) != $signed(4'd8)) || (((i + i[1:0]) != 13) || ((i | 3'd1) < 6'd11)))) v[i[1:0]] <= d; if (({i[0],i[1]} != $signed(4'd15))) v[0] <= e; if (!((i[3:1] <= 7) || (i != 6'd9))) v[j] <= (i[3:1] * 2); end
  always @(posedge clk) begin if ((k > 6'd15)) v[0] <= (i / 4); if (($signed((i[1:0] + i[1:0])) < 1)) v[3] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (!($signed((i[1:0] >> 2)) > 6'd4)) m[j] <= d; if (($signed(i[1:0]) <= $signed(4'd6))) m[({i[0],i[1]} >> 1)] <= ~d; q <= m[j]; end
endmodule
