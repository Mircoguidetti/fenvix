module p109(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!(({k, i} > 12) && (j < 14))) v[3] <= $signed({i[0],i[1]}); else if ((((i != 5'd3) && ($signed(i) < $signed(4'd10))) && (3 >= $signed((j * 3))))) v[6] <= e; end
  always @(posedge clk) begin if ((((8 != (i << 1)) || ((k * 6) <= 5'd5)) && ((i > 7) && ($signed(k) > 9)))) v[i[1:0]] <= d; end
  logic [3:0] m [5]; always @(posedge clk) begin if ((((k >= 5'd4) && ($signed({i[0],i[1]}) >= 12)) && (i[1:0] == $signed(4'd3)))) m[i] <= d; if (((i[1:0] ^ 3'd5) >= 5'd5)) m[{2{i[1:0]}}] <= ~d; q <= m[j]; end
endmodule
