module p180(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (($signed(i[2:1]) < 14)) v[i[1:0]] <= ~d; end
  always @(posedge clk) begin if ((({i[0],i[1]} ^ 1) >= 10)) v[j] <= d; else if (!(((k / 4) > 3) && (k < $signed(4'd7)))) v[2] <= d; end
  always @(posedge clk) begin if (((((j ^ 3'd5) != 13) && ((i[1:0] + 4) >= 0)) || (5'd10 < $signed((~i[2:1]))))) v[{i[2:1], 1'b0, i[2:1]}] <= e; else if (((($signed(j) > 5) ? i[2:1] : i[2:1]) <= $signed(4'd10))) v[5] <= ~d; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((((k >> 0) <= $signed(4'd7)) || (5'd0 < (i ^ 4)))) m[i] <= d; else if ((((k % 6) <= 12) || (k == $signed(4'd3)))) m[({i[0],i[1]} >> 1)] <= ~d; q <= m[j]; end
endmodule
