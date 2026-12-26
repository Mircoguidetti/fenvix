module p9(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((({2{i[3:1]}} <= 6'd12) || ($signed((i[1:0] ^ j)) > 0))) v[i] <= e; end
  always @(posedge clk) begin if (((i[1:0] <= $signed(4'd11)) && (($signed((k >> 0)) >= 4) && ((i / 5) < 6'd8)))) v[i[1:0]] <= (i[3:1] / 5); if ((({k, j} == 6'd8) || ((j < 12) || (14 != (i[1:0] << 1))))) v[14] <= e; end
  logic [3:0] m [5]; always @(posedge clk) begin if (((k / 2) == $signed(4'd11))) m[i] <= d; else if ((($signed({i[0],i[1]}) >= $signed(4'd4)) || ((~k) < 6'd8))) m[{2{i[3:1]}}] <= ~d; q <= m[j]; end
endmodule
