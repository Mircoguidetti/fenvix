module t(input clk, input [7:0] a, input [7:0] b, output logic [7:0] y [2], output logic [7:0] z);
 logic [7:0] g, y0, y1; assign y[0] = y0; assign y[1] = y1; assign z = g;
 always_ff @(posedge clk) begin g <= g + a; y1 <= (g ^ 8'h0f) + (a ^ 8'h55); y0 <= b; end
endmodule
