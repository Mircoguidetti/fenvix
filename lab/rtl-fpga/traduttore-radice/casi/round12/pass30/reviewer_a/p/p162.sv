module p162(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((($signed(4'd1) > {2{i[1:0]}}) && (((i[2:1] | 6) > 5'd5) || ((i[2:1] / 7) <= $signed(4'd9))))) v[j +: 2] <= e; end
  always @(posedge clk) begin if (((i % 7) == 5'd8)) v[j[1:0]] <= d; end
  always @(posedge clk) begin if (!((i[1:0] / 4) <= $signed(4'd2))) v[i +: 3] <= ~d; else if (((i << 1) > $signed(4'd10))) v[2] <= ~d; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((!((i - 3) == 1) || ((i[1:0] * 7) >= 4))) m[j] <= d; else if (((i[2:1] != 5'd1) || (5'd4 == $signed(i[1:0])))) m[(($signed(4'd11) >= ((j <= 5'd14) ? i[1:0] : j)) ? j : k)] <= ~d; q <= m[j]; end
endmodule
