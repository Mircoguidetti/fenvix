module p104(input clk, input [2:0] i, input [2:0] j, input [1:0] k, input [3:0] d, input e, output logic [5:0] v, output logic [3:0] q);
  always @(posedge clk) begin if ((((i != 3) && ($signed((i[1:0] % 5)) <= 14)) && !((i | 3'd4) < 5'd6))) v[i] <= e; end
  always @(posedge clk) begin if ((((i[1:0] <= $signed(4'd2)) && (i > 5'd13)) && ((j >= 1) || (5'd8 > k)))) v[i +: 3] <= d; else if ((5'd3 > i[2:1])) v[i] <= ~d; else if ((((~j) < $signed(4'd13)) && ($signed($signed(j)) != 5'd10))) v[i[1:0]] <= d; end
  always @(posedge clk) begin if ((i[1:0] <= $signed(4'd9))) v[j +: 3] <= d; end
  logic [3:0] m [8]; always @(posedge clk) begin if ((5'd2 < (~j))) m[j] <= d; else if (((1 >= $signed({{i[0],i[1]}, 1'b1, {i[0],i[1]}})) || ((i[1:0] % 2) < 5'd5))) m[(j | 3'd3)] <= ~d; q <= m[j]; end
endmodule
