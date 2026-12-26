module p166(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((((({i[0],i[1]} / 2) < $signed(4'd0)) && ((($signed((i[1:0] % 5)) >= $signed(4'd11)) ? i[1:0] : {i[0],i[1]}) <= $signed(4'd12))) || ((({i[0],i[1]} * 7) != 9) || ($signed((i + 4)) >= 2)))) v[i +: 2] <= {2{{i[0],i[1]}}}; end
  always @(posedge clk) begin if (((j != $signed(4'd5)) && !((j << 2) <= 6'd15))) v[(~k)] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (((((i[3:1] << 1) < 6'd13) || ($signed(4'd7) != $signed({j, 1'b1, j}))) && (({i[0],i[1]} != 0) || (i > 6'd6)))) m[j] <= d; else if (((i[3:1] * 7) < 6)) m[{i[3:1], 1'b1, i[3:1]}] <= ~d; q <= m[j]; end
endmodule
