module dv1(input clk, input [7:0] a, b, output logic [7:0] y1, y2, y3, y4, output [7:0] y5, y6, y7, y8);
 logic [7:0] k; always_ff @(posedge clk) k <= 8'd0;
 logic [7:0] u; 
 logic [7:0] e = 8'd0;
 logic [7:0] g; initial g = 0;
 logic [7:0] h; always_ff @(posedge clk) h <= h;
 always_ff @(posedge clk) begin y1 <= (a+k)/a; y2 <= (a+u)/a; y3 <= (a+e)/a; y4 <= (a+g)/a; end
 assign y5 = (a^k)/a; assign y6 = (a|u)/a; assign y7 = (b+h)/b; assign y8 = (b + g)/b;
endmodule
