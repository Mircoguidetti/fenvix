module p27(input clk, input [3:0] i, input [3:0] j, input [1:0] k, input [3:0] d, input e, output logic [15:0] v, output logic [3:0] q);
  always @(posedge clk) begin if (((((k >> 1) == 0) && ((i & i[1:0]) == 6'd14)) || ($signed(4'd9) >= $signed((i >> 2))))) v[11] <= e; end
  always @(posedge clk) begin if (($signed((({i[0],i[1]} > 6'd0) ? {i[0],i[1]} : {i[0],i[1]})) < $signed(4'd9))) v[j] <= {i, 1'b0, i}; end
  logic [3:0] m [5]; always @(posedge clk) begin if (((k + 6) < $signed(4'd1))) m[i] <= d; else if (((i >= $signed(4'd14)) && (i[1:0] < $signed(4'd6)))) m[(((i[3:1] / 3) != $signed(4'd14)) ? {i[0],i[1]} : i)] <= ~d; q <= m[j]; end
endmodule
