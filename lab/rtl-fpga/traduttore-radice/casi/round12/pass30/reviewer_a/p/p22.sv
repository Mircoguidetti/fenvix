module p22(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (({i[0],i[1]} > 3)) v[i[1:0]] <= d; if ((5'd6 < $signed({i[0],i[1]}))) v[j +: 2] <= ~d; if ((((((j < 9) ? {i[0],i[1]} : j) >= 5'd15) ? j : {i[0],i[1]}) >= 7)) v[j] <= e; end
  always @(posedge clk) begin if ((($signed({i[0],i[1]}) <= 5) || ($signed(({i[0],i[1]} >> 0)) <= $signed(4'd6)))) v[3] <= ~d; if ((!((i ^ 3'd7) < 5'd15) || (($signed(j) > 6) || ((i[2:1] & 3'd7) == 5'd4)))) v[j[1:0]] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (((i < $signed(4'd2)) || ((5'd14 >= $signed((j << 1))) || (k > 4)))) m[i] <= d; else if (((i - 6) < $signed(4'd14))) m[(i / 3)] <= ~d; q <= m[j]; end
endmodule
