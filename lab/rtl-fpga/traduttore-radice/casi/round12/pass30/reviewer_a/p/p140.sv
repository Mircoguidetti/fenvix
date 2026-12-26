module p140(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!((i[2:1] < 5'd12) && ({2{j}} != $signed(4'd15)))) v[(i[2:1] << 0)] <= (j << 1); end
  always @(posedge clk) begin if (((k == 5'd11) && (((({i[0],i[1]} | 3'd5) != 1) ? i : i) > $signed(4'd14)))) v[j +: 3] <= {i, 1'b1, i}; if (!(15 < $signed(i))) v[(i[2:1] % 2)] <= ~d; if (((j == 5'd2) || (k <= 5))) v[2] <= {i, j}; end
  logic [3:0] m [8]; always @(posedge clk) begin if (($signed(i) >= 15)) m[i] <= d; if (((i >= 15) && (i[1:0] >= 5'd7))) m[(i >> 0)] <= ~d; q <= m[j]; end
endmodule
