module p1(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [7:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (!((i == 5'd0) || (i[2:1] < 3))) v[j +: 2] <= e; end
  always @(posedge clk) begin if (((~i) > $signed(4'd15))) v[(i / 3)] <= (i * 7); else if (($signed((i[1:0] + k)) >= $signed(4'd12))) v[j[1:0]] <= ~d; else if (({i[1:0], {i[0],i[1]}} != 13)) v[2] <= (i[2:1] >> 2); end
  logic [3:0] m [8]; always @(posedge clk) begin if (($signed(4'd2) != $signed(k))) m[j] <= d; if (({2{i[2:1]}} == 14)) m[(i << 1)] <= ~d; q <= m[j]; end
endmodule
