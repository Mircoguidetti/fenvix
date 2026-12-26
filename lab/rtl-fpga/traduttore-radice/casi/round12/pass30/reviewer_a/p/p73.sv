module p73(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((i[2:1] / 4) == 5'd5)) v[j +: 2] <= ~d; else if ((({i[0],i[1]} % 1) < 5'd6)) v[4] <= (~j); end
  always @(posedge clk) begin if (({{i[0],i[1]}, j} > 3)) v[2] <= ({i[0],i[1]} * 4); else if (((i[2:1] - {i[0],i[1]}) > $signed(4'd9))) v[i +: 3] <= (j + 3'd6); else if (((({2{i}} > 11) && ($signed((((i & i) != 9) ? i[1:0] : i)) != $signed(4'd7))) && (({2{k}} == 11) || ((i[1:0] >> 1) <= 5'd12)))) v[i[1:0]] <= ~d; end
  always @(posedge clk) begin if ((i == $signed(4'd3))) v[i[1:0]] <= d; else if (({2{i[1:0]}} >= 2)) v[i +: 2] <= e; else if (!(5'd4 != $signed((i ^ i[1:0])))) v[j[1:0]] <= e; end
  logic [3:0] m [8]; always @(posedge clk) begin if (((({k, 1'b1, k} == 5'd9) && ($signed(4'd14) < {i[0],i[1]})) && ($signed(i[1:0]) >= 5'd9))) m[i] <= d; else if ((($signed(k) == $signed(4'd15)) && ((j * 7) <= $signed(4'd12)))) m[(i[2:1] - i[2:1])] <= ~d; q <= m[j]; end
endmodule
