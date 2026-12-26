module p147(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((($signed((i[1:0] / 4)) == 6) && (j <= $signed(4'd15)))) v[i +: 3] <= e; if (((11 >= (i[1:0] & i)) || ({i, i[1:0]} > $signed(4'd13)))) v[6] <= ~d; if (((j << 1) <= $signed(4'd2))) v[i +: 3] <= (k - j); end
  always @(posedge clk) begin if ((!({k, i} <= 6'd13) || (((i << 1) >= $signed(4'd13)) && (6'd8 == i[3:1])))) v[j] <= d; else if ((($signed(((((j != 13) ? i[3:1] : i) > 9) ? i[1:0] : k)) > 1) || !($signed(i) != $signed(4'd8)))) v[6] <= (j / 7); end
  logic [3:0] m [8]; always @(posedge clk) begin if (((j == 6'd3) && ((i[3:1] ^ i[1:0]) > 4))) m[j] <= d; else if (!($signed((i % 2)) != 6'd8)) m[(j / 4)] <= ~d; q <= m[j]; end
endmodule
