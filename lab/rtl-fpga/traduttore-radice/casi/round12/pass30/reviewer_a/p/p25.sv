module p25(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (($signed(4'd9) >= $signed(k))) v[(i[2:1] ^ 5)] <= (i[2:1] << 2); else if ((((i / 4) == 5'd14) || (((i[2:1] * 2) == 6) && (j < 5'd2)))) v[i +: 2] <= d; end
  always @(posedge clk) begin if (((($signed(i) != 5'd1) || ((i >> 2) == 5'd3)) && !((i[1:0] + 3'd1) > 1))) v[i +: 3] <= (i[2:1] | 3'd6); else if ((3 != ({i[0],i[1]} + 3'd7))) v[3] <= e; end
  logic [3:0] m [8]; always @(posedge clk) begin if (((i - 2) != $signed(4'd7))) m[j] <= d; else if (((5'd2 <= i) && (5'd11 != {i, 1'b1, i}))) m[(i >> 0)] <= ~d; q <= m[j]; end
endmodule
