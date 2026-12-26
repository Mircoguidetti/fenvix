module p161(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (($signed(k) != 5'd15)) v[2] <= (i | 4); else if ((!(i[1:0] != 5'd11) && (5'd2 > {i[2:1], 1'b0, i[2:1]}))) v[i] <= ~d; else if (((i >> 0) < $signed(4'd7))) v[j[1:0]] <= ~d; end
  always @(posedge clk) begin if ((({i[0],i[1]} / 7) > 9)) v[j[1:0]] <= $signed(i); if (((($signed(4'd4) < $signed((k / 7))) || (j != $signed(4'd15))) || ((k / 1) >= $signed(4'd8)))) v[j[1:0]] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((((13 >= $signed((k & 3'd2))) || ((k | 3'd7) > $signed(4'd0))) || ((i + j) >= 10))) m[j] <= d; else if (((($signed((i[2:1] ^ 2)) >= $signed(4'd3)) ? i[1:0] : k) == 5'd3)) m[{2{i}}] <= ~d; q <= m[j]; end
endmodule
