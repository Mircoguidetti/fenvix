module p123(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((i[1:0] <= 10) && ((6'd2 != i[3:1]) && (k >= $signed(4'd13))))) v[(j / 7)] <= ~d; else if ((k != 10)) v[j] <= ~d; end
  always @(posedge clk) begin if (((((j & 3'd1) >= 13) && (k == 13)) || (($signed((($signed(4'd10) >= $signed((((i >> 1) <= 6'd4) ? i : {i[0],i[1]}))) ? i : i[1:0])) >= 6'd5) && ((k | 5) > 6'd4)))) v[1] <= e; end
  logic [3:0] m [5]; always @(posedge clk) begin if (($signed(k) != 13)) m[j] <= d; else if (($signed(i) <= 6'd3)) m[(i[1:0] % 3)] <= ~d; q <= m[j]; end
endmodule
