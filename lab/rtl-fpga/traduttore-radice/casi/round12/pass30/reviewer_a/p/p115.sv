module p115(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((({i[0],i[1]} / 3) > $signed(4'd10)) && (((i % 2) <= $signed(4'd3)) && ($signed(i[2:1]) <= $signed(4'd7))))) v[5] <= e; if ((({k, 1'b0, k} <= $signed(4'd6)) && (15 < (i + 3'd5)))) v[i] <= d; if (!(i > 5'd11)) v[0] <= e; end
  always @(posedge clk) begin if (((k | i) <= 3)) v[j[1:0]] <= e; if ((((k >> 1) <= 10) || ((j < 0) || (i < 5'd12)))) v[i] <= e; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((i > $signed(4'd4))) m[j] <= d; else if ((((i << 1) <= $signed(4'd2)) || ($signed((i[1:0] << 1)) == $signed(4'd8)))) m[({i[0],i[1]} << 1)] <= ~d; q <= m[j]; end
endmodule
