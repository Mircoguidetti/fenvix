module p8(input clk, input [3:0] a, input e, output logic [7:0] o, output logic [7:0] o2);
  logic t [2][2]; always_comb begin t[1] = '{1'b0, 1'b0}; t[1][1] = e; end always_ff @(posedge t[1][1]) o <= o + 1; assign o2 = t[0][0];
endmodule
