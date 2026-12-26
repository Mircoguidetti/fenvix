module p196(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((k < $signed(4'd8))) v[i] <= e; else if ((!($signed(k) >= $signed(4'd0)) || ($signed((i | i)) != 9))) v[j +: 2] <= (i[2:1] & 3'd2); else if ((($signed((i * 7)) == $signed(4'd15)) || ((5'd7 <= (k << 0)) && ({k, 1'b0, k} != 13)))) v[i +: 3] <= e; end
  always @(posedge clk) begin if (((k + 3'd6) > $signed(4'd1))) v[1] <= (i[1:0] + 2); else if (!((i ^ i[2:1]) >= $signed(4'd13))) v[i] <= (i << 2); end
  logic [3:0] m [5]; always @(posedge clk) begin if (((((j + j) > $signed(4'd13)) ? i : i[1:0]) > 8)) m[j] <= d; if ((((i[1:0] >> 1) <= $signed(4'd12)) || ({i[0],i[1]} <= 5'd3))) m[(k | i)] <= ~d; q <= m[j]; end
endmodule
