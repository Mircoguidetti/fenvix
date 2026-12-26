module p10(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((!((i | i[3:1]) <= 3) || (($signed(i[3:1]) > 6'd3) && ($signed((j >> 2)) >= $signed(4'd15))))) v[j +: 3] <= d; else if (((({i[0],i[1]} != 6'd14) || ($signed((i + i[1:0])) >= $signed(4'd12))) || (((($signed((i[3:1] & 3'd6)) < 13) ? i : i) != 3) || ($signed((i | 4)) < 6'd5)))) v[j] <= d; else if ((($signed(k) > 6'd0) && (((i[1:0] + 6) > $signed(4'd13)) && ((i[1:0] >> 1) > 6'd5)))) v[i +: 2] <= d; end
  always @(posedge clk) begin if (!((i <= 6'd3) || ($signed(j) != 6'd2))) v[(i + i[3:1])] <= {2{k}}; if (((6'd2 < (i + 7)) || ((k / 4) != 5))) v[j +: 2] <= e; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((j >= 3)) m[j] <= d; else if (((i[1:0] == 8) || ((i << 1) < $signed(4'd1)))) m[(k - 3'd4)] <= ~d; q <= m[j]; end
endmodule
