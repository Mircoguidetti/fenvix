module p158(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (({2{{i[0],i[1]}}} != 5'd2)) v[i] <= e; else if ((($signed(({i[0],i[1]} / 3)) != 5) || (k > 6))) v[i +: 2] <= (i[1:0] << 1); end
  always @(posedge clk) begin if ((((i + 3'd6) != 5'd6) || (13 <= j))) v[i] <= e; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((((i[1:0] != 9) || ($signed(({i[0],i[1]} - i[1:0])) > 5'd3)) || (({i[0],i[1]} ^ 3'd6) < 5'd13))) m[i] <= d; else if ((j == 5'd2)) m[(i - 3'd1)] <= ~d; q <= m[j]; end
endmodule
