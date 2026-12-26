module p20(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((k >= 6'd5)) v[0] <= e; else if ((($signed(({i[0],i[1]} / 7)) > 6) && (i != 6'd1))) v[i] <= (k >> 1); else if ((($signed({2{j}}) == 6'd4) || (((i[3:1] / 6) != 6'd4) && (6'd1 >= (i[3:1] - i))))) v[j +: 2] <= e; end
  always @(posedge clk) begin if (($signed((i / 3)) != 1)) v[i +: 2] <= e; if ((i == 6'd13)) v[i[1:0]] <= (j * 5); if ((((i[3:1] ^ 7) != 2) || ((6'd15 <= $signed({i, k})) && ((i * 1) < 6'd1)))) v[i] <= ~d; end
  always @(posedge clk) begin if ((({k, 1'b1, k} != 6) || ((k % 7) == $signed(4'd2)))) v[2] <= ~d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (((({i, j} <= 6'd3) || (i != $signed(4'd13))) && ((i[3:1] < 6'd0) || ($signed(4'd5) >= (i * 7))))) m[j] <= d; if ((((i * 4) < $signed(4'd12)) && ((k * 4) <= $signed(4'd15)))) m[(i / 1)] <= ~d; q <= m[j]; end
endmodule
