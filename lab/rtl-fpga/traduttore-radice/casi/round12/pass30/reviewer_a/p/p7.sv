module p7(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((j >= 1) || (({i[0],i[1]} < 1) || (i[2:1] == $signed(4'd3))))) v[10] <= d; else if ((({i, i[1:0]} == $signed(4'd14)) && !(i > 6))) v[j +: 3] <= ~d; else if ((!({i[2:1], 1'b1, i[2:1]} != 8) || ($signed((i[2:1] & i)) < $signed(4'd3)))) v[{i[2:1], 1'b0, i[2:1]}] <= (i[1:0] << 1); end
  always @(posedge clk) begin if ((!(i <= 5'd12) || (((i[1:0] + 5) <= 5'd13) || (j > 1)))) v[i +: 3] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (($signed(i) < 2)) m[j] <= d; if ((5'd5 < i[1:0])) m[((j == 5'd2) ? i : i)] <= ~d; q <= m[j]; end
endmodule
