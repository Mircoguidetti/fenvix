module p21(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((k ^ i[1:0]) >= $signed(4'd13))) v[6] <= ~d; if (($signed((i * 1)) <= 6'd9)) v[j +: 3] <= d; end
  always @(posedge clk) begin if ((((6'd1 <= (i[3:1] - 3'd5)) || ((~i[3:1]) >= 2)) && ((i % 4) < 1))) v[j +: 2] <= (i[3:1] * 7); end
  always @(posedge clk) begin if (((((k + 6) <= 12) || ({i[0],i[1]} <= 13)) && (((k | 3'd4) <= 6'd14) || (j > 6'd15)))) v[{k, j}] <= d; else if (((i > 6'd0) || (((~i) != 0) && ($signed(4'd5) >= ({i[0],i[1]} | j))))) v[(i[3:1] & 3'd1)] <= e; else if ((($signed((k * 7)) != $signed(4'd9)) && ((14 != i) || ({i[0],i[1]} < $signed(4'd3))))) v[(i[3:1] / 6)] <= (i & 3'd6); end
  logic [3:0] m [5]; always @(posedge clk) begin if ((6'd11 != ({i[0],i[1]} ^ i))) m[i] <= d; else if ((((~j) == 12) || (3 == (~i)))) m[({i[0],i[1]} - k)] <= ~d; q <= m[j]; end
endmodule
