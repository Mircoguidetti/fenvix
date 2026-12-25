module sub2(input clk, input [7:0] r, b, output [7:0] q); wire [7:0] w = r; assign q = w; endmodule
module tw2(input clk, input [7:0] a, b, output logic [7:0] y, z, output [7:0] q);
 logic [7:0] r; wire [7:0] \s.w = b ^ a;
 sub2 s(clk, r, b, q);
 always @(posedge clk) y <= \s.w ;
 always @(posedge clk) r = a + b;
 always @(posedge clk) z <= \s.w + q;
endmodule
