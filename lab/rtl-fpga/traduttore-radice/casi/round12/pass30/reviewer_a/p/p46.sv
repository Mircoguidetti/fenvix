module p46(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (({i[0],i[1]} > 4)) v[2] <= e; else if ((k != $signed(4'd0))) v[(j * 1)] <= (i - i); else if (!($signed(i) > 6'd10)) v[i] <= d; end
  always @(posedge clk) begin if (($signed($signed(j)) == 5)) v[i] <= ({i[0],i[1]} * 4); if (($signed(4'd11) < (i[3:1] | 3'd3))) v[j +: 2] <= e; end
  logic [3:0] m [5]; always @(posedge clk) begin if ((((($signed(4'd8) >= (i[1:0] - 3'd3)) ? {i[0],i[1]} : j) == 11) || ($signed((i << 2)) > $signed(4'd11)))) m[j] <= d; if (((j <= $signed(4'd14)) || (6'd12 >= j))) m[(j - 1)] <= ~d; q <= m[j]; end
endmodule
