module p37(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((5'd0 == $signed({2{i[2:1]}})) && ({i[0],i[1]} < $signed(4'd9)))) v[i +: 2] <= (i[1:0] / 5); else if ((((i >> 0) >= $signed(4'd10)) && (i[1:0] > 5'd1))) v[j +: 3] <= d; end
  always @(posedge clk) begin if ((($signed((~{i[0],i[1]})) >= 5'd12) || ((k % 2) < $signed(4'd8)))) v[i +: 2] <= ~d; else if (({i, i} < 7)) v[i[1:0]] <= d; end
  always @(posedge clk) begin if (((({i[2:1], 1'b0, i[2:1]} < 5'd15) || (({i[0],i[1]} >> 0) != 7)) && (5'd5 < $signed((j / 3))))) v[i +: 2] <= ~d; if ((j > $signed(4'd7))) v[i +: 3] <= e; if (($signed(({i[0],i[1]} << 1)) >= 11)) v[j] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((!($signed((i ^ i[1:0])) > $signed(4'd6)) && (((i << 1) < 4) && ($signed(k) == $signed(4'd4))))) m[i] <= d; if ((5'd0 > i)) m[(i % 2)] <= ~d; q <= m[j]; end
endmodule
