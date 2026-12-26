module p105(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!((k | j) != 5'd14)) v[7] <= (i[1:0] ^ j); if ((({i[0],i[1]} ^ 3'd5) == 4)) v[j +: 2] <= ~d; end
  always @(posedge clk) begin if ((!(({i[0],i[1]} | i) < 5'd2) && (($signed(4'd1) <= (i[2:1] % 5)) || (j < $signed(4'd5))))) v[9] <= ~d; if (!(($signed(({i[0],i[1]} - 5)) != 5'd11) && ((i % 4) < 5'd11))) v[j] <= d; if (!(j < $signed(4'd11))) v[5] <= (i * 2); end
  logic [3:0] m [5]; always @(posedge clk) begin if (((~i[2:1]) >= $signed(4'd2))) m[j] <= d; else if (($signed(4'd8) >= k)) m[(~{i[0],i[1]})] <= ~d; q <= m[j]; end
endmodule
