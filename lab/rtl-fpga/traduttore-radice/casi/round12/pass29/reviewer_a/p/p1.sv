module p1(input clk, input [3:0] a, input e, output logic [7:0] o, output logic [7:0] o2);
  logic [3:0] t [2]; always_ff @(posedge clk) begin t = '{4'd0, 4'd0}; t[1] = a; end always_ff @(posedge t[1][0]) o <= o + 1; assign o2 = t[0];
endmodule
