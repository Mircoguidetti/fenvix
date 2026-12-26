module p145(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((~i[2:1]) <= 10)) v[i[1:0]] <= d; end
  always @(posedge clk) begin if ((((k & 4) != 12) && (($signed(j) != 3) || ((k + 2) <= 5'd3)))) v[j] <= d; else if (($signed(i) >= 4)) v[j[1:0]] <= d; end
  logic [3:0] m [5]; always @(posedge clk) begin if ((5 > $signed(k))) m[i] <= d; else if ((($signed((i[1:0] / 4)) < $signed(4'd12)) || (i <= 5'd6))) m[((j >= 5'd3) ? {i[0],i[1]} : i[1:0])] <= ~d; q <= m[j]; end
endmodule
