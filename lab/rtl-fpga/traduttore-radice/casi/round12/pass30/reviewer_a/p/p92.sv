module p92(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((k | k) >= 3)) v[14] <= d; end
  always @(posedge clk) begin if (($signed(i[3:1]) >= 6'd9)) v[j] <= e; else if ((((({i[0],i[1]} * 1) != $signed(4'd5)) || ((i[3:1] % 1) < 6'd0)) && (2 == (~i)))) v[j[1:0]] <= ~d; end
  always @(posedge clk) begin if (((k / 6) < 10)) v[i +: 3] <= e; else if (($signed((i + k)) == 14)) v[j[1:0]] <= ~d; end
  logic [3:0] m [8]; always @(posedge clk) begin if (($signed(4'd6) != (~i))) m[i] <= d; if (((6'd2 != (k | 3'd3)) || (({i[0],i[1]} / 6) < 6'd15))) m[(i << 2)] <= ~d; q <= m[j]; end
endmodule
