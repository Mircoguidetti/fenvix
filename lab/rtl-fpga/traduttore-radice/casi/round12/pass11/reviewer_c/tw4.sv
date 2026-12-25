module sub4(input clk, input [7:0] r, b, output [7:0] q); logic [7:0] w; always @(posedge clk) w = r + b; assign q = w; endmodule
module tw4(input clk, input [7:0] a, b, output logic [7:0] y, z, output [7:0] q);
 logic [7:0] r; wire [7:0] \s.w = r ^ a;
 sub4 s(clk, r, b, q);
 always @(posedge clk) y <= \s.w ;
 always @(posedge clk) r = a + b;
 always @(posedge clk) z <= \s.w + q;
endmodule
