module p126(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((i != $signed(4'd2)) && ((i[1:0] - 3'd7) == 6'd2))) v[j +: 3] <= d; else if (($signed({2{i[1:0]}}) >= $signed(4'd5))) v[i] <= d; else if ((((({i[0],i[1]} << 0) == $signed(4'd6)) || (({i[0],i[1]} ^ i) <= $signed(4'd9))) && (((k >> 0) == 6'd4) && ((i >> 2) != 6'd13)))) v[(i[3:1] & 3'd3)] <= e; end
  always @(posedge clk) begin if (((($signed(4'd2) > j) || ((i & 4) != $signed(4'd9))) && !(i[1:0] < 6'd2))) v[i +: 2] <= {{i[0],i[1]}, {i[0],i[1]}}; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((((k != 5) && ($signed(i[3:1]) > 7)) && !({i, 1'b0, i} == $signed(4'd0)))) m[i] <= d; if (({i[0],i[1]} != 6'd12)) m[(k | 2)] <= ~d; q <= m[j]; end
endmodule
