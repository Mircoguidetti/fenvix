module p142(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((((i - 2) <= $signed(4'd7)) && ((i != 6) && ((i & 4) <= 9)))) v[i[1:0]] <= ~d; else if ((($signed((i[1:0] | 4)) != $signed(4'd15)) || (((i & 3'd7) < 11) || (i[1:0] == 5'd4)))) v[{i[1:0], {i[0],i[1]}}] <= (i[1:0] % 7); end
  always @(posedge clk) begin if (({i, i} < 1)) v[4] <= {k, 1'b1, k}; if (!({2{{i[0],i[1]}}} < 6)) v[j +: 3] <= d; end
  logic [3:0] m [5]; always @(posedge clk) begin if ((((i[1:0] % 3) == $signed(4'd3)) && (((i[2:1] & i) == 5'd11) || ($signed((j >> 0)) != 11)))) m[j] <= d; if (($signed(4'd6) >= (i ^ j))) m[(i[2:1] / 1)] <= ~d; q <= m[j]; end
endmodule
