module p154(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((((6'd9 == $signed($signed({i[0],i[1]}))) && ((i % 7) < 7)) && ((j == $signed(4'd3)) && (j == 8)))) v[i] <= ({i[0],i[1]} ^ 3); end
  always @(posedge clk) begin if ((i <= $signed(4'd3))) v[j[1:0]] <= d; else if (((($signed((i + 4)) < 6'd7) || (i[3:1] < 4)) || !((k - 1) >= 0))) v[j +: 3] <= ~d; end
  logic [3:0] m [5]; always @(posedge clk) begin if (((($signed((j ^ 3'd4)) < 6'd9) && ($signed(i[3:1]) >= 6'd12)) || ({j, 1'b1, j} != $signed(4'd2)))) m[i] <= d; if ((j > $signed(4'd11))) m[(i[3:1] << 2)] <= ~d; q <= m[j]; end
endmodule
