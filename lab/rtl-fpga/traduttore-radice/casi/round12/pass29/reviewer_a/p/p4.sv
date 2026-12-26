module p4(input clk, input [3:0] a, input e, output logic [7:0] o, output logic [7:0] o2);
  logic t [2][2]; always_ff @(posedge clk) begin t[1] = '{1'b0, 1'b0}; if (e) t[1][1] = 1'b1; end always_ff @(posedge t[1][1]) o <= o + 1; assign o2 = t[0][0];
endmodule
