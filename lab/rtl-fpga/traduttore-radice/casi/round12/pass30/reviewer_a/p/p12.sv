module p12(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((i[1:0] != 6'd11)) v[11] <= e; else if (!(($signed((~{i[0],i[1]})) == 10) || ((i & j) > 6'd9))) v[j[1:0]] <= e; else if (((({i[0],i[1]} <= $signed(4'd9)) || (i < 15)) && (i <= 6'd11))) v[1] <= (i[1:0] / 5); end
  always @(posedge clk) begin if (((($signed(4'd3) != (~{i[0],i[1]})) && ((~{i[0],i[1]}) > 6'd14)) || (($signed(4'd2) != (i[1:0] % 3)) && ((i[3:1] << 1) > 10)))) v[4] <= ~d; else if ((((~i) >= 10) && ((0 < (i * 7)) || ({{i[0],i[1]}, 1'b1, {i[0],i[1]}} < 6'd2)))) v[i[1:0]] <= $signed(k); end
  always @(posedge clk) begin if (({2{k}} < 12)) v[j[1:0]] <= ~d; else if (({i[0],i[1]} == 6'd8)) v[13] <= ~d; else if ((k != $signed(4'd14))) v[j[1:0]] <= d; end
  logic [3:0] m [5]; always @(posedge clk) begin if (((i / 6) > 4)) m[j] <= d; if ((($signed(4'd12) < $signed(({i[0],i[1]} / 1))) || (6'd5 >= {i[0],i[1]}))) m[(k & 6)] <= ~d; q <= m[j]; end
endmodule
