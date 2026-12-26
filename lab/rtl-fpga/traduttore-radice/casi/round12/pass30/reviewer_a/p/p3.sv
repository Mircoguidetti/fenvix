module p3(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!($signed((k + 3'd3)) > 13)) v[j[1:0]] <= e; else if (!($signed(i[2:1]) < 5'd1)) v[j[1:0]] <= ~d; else if (((i % 6) == 9)) v[4] <= d; end
  always @(posedge clk) begin if (($signed(i) == 5'd7)) v[j[1:0]] <= (i[1:0] << 1); end
  logic [3:0] m [5]; always @(posedge clk) begin if (((((i - i[1:0]) > 5'd9) && ((j >> 1) == 5'd15)) || ({2{k}} >= 5'd13))) m[j] <= d; if ((({2{i}} == 5'd8) && ((i % 6) <= $signed(4'd5)))) m[(k & 1)] <= ~d; q <= m[j]; end
endmodule
