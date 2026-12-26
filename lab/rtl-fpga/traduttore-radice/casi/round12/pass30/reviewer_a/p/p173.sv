module p173(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [11:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (($signed((k >> 1)) >= 6'd14)) v[i[1:0]] <= e; else if (((i / 1) >= 6'd1)) v[(i[1:0] | 4)] <= ~d; else if ((((i < $signed(4'd14)) && ($signed((~i)) < 6'd0)) || (((i >> 0) == 6'd7) && (j != 7)))) v[j[1:0]] <= d; end
  always @(posedge clk) begin if (((i % 6) < 3)) v[i[1:0]] <= e; else if (($signed(4'd9) <= k)) v[i] <= d; end
  always @(posedge clk) begin if (((i[3:1] != 13) && (($signed(4'd8) >= $signed({2{i[1:0]}})) && (i < 6'd9)))) v[i +: 2] <= e; end
  logic [3:0] m [5]; always @(posedge clk) begin if ((($signed((j ^ 3'd1)) < 0) || (($signed((~i[1:0])) < 6'd7) && ((({2{k}} == $signed(4'd6)) ? {i[0],i[1]} : j) > 6'd2)))) m[j] <= d; else if ((i >= 6'd13)) m[({i[0],i[1]} + 7)] <= ~d; q <= m[j]; end
endmodule
