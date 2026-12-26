module p48(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!(({i[0],i[1]} ^ 3'd4) > 8)) v[i] <= (i[1:0] * 7); if ((i[2:1] > $signed(4'd0))) v[6] <= (($signed(4'd3) <= {{i[0],i[1]}, i}) ? k : {i[0],i[1]}); if ((((i[1:0] >= $signed(4'd15)) && (2 <= (~i))) || (0 != i[1:0]))) v[i[1:0]] <= ~d; end
  always @(posedge clk) begin if (((7 >= $signed((i ^ 7))) && ((k * 6) != 5'd4))) v[j +: 3] <= e; else if ((!(i > 5'd3) && ({i[2:1], i} < 14))) v[i[1:0]] <= ~d; end
  always @(posedge clk) begin if ((!(14 <= (j % 2)) || (($signed(4'd6) != $signed($signed(i[2:1]))) && (k == 9)))) v[i[1:0]] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (({i[0],i[1]} == 5'd1)) m[i] <= d; if (((i * 3) > 5'd9)) m[(j & 3'd4)] <= ~d; q <= m[j]; end
endmodule
