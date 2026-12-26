module p195(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((i[1:0] > $signed(4'd6))) v[9] <= (k * 6); end
  always @(posedge clk) begin if (((i * 3) <= 0)) v[i[1:0]] <= e; else if ((($signed({j, i[1:0]}) <= 14) || !($signed((i[1:0] & 3'd4)) <= 5'd13))) v[i[1:0]] <= e; end
  always @(posedge clk) begin if ((i[1:0] <= $signed(4'd1))) v[j[1:0]] <= (i * 7); if (($signed(j) >= 5'd15)) v[4] <= d; end
  logic [3:0] m [5]; always @(posedge clk) begin if (((5'd4 > (i[2:1] / 6)) || ($signed((i[1:0] / 7)) != 5'd7))) m[j] <= d; if (({i, 1'b1, i} > $signed(4'd4))) m[({i[0],i[1]} % 4)] <= ~d; q <= m[j]; end
endmodule
