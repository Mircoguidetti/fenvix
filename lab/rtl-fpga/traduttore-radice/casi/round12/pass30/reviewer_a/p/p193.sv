module p193(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((j >= 4) || (({i[0],i[1]} * 3) <= 5'd13))) v[i +: 2] <= e; else if (!(((i + 3'd4) >= 2) && (5'd12 < i))) v[1] <= d; else if (((i & 3'd6) >= $signed(4'd2))) v[13] <= ~d; end
  always @(posedge clk) begin if (((((i[1:0] / 1) == $signed(4'd3)) && (15 != $signed({2{i[1:0]}}))) && ($signed((i / 1)) <= $signed(4'd3)))) v[j[1:0]] <= d; else if (((j * 4) == 5'd4)) v[j] <= d; else if (((((j ^ i) != 5'd7) || (j != 5'd13)) && (({i[0],i[1]} <= 9) || ({k, i[1:0]} > 5'd15)))) v[j +: 3] <= (i[1:0] | k); end
  logic [3:0] m [8]; always @(posedge clk) begin if ((($signed(i) == 7) || (((k * 2) > 7) || ((i[2:1] % 2) <= 3)))) m[i] <= d; if ((((({i[0],i[1]} != 5'd15) ? i : k) > $signed(4'd11)) || ((~i) > 5'd2))) m[(i - 3'd1)] <= ~d; q <= m[j]; end
endmodule
