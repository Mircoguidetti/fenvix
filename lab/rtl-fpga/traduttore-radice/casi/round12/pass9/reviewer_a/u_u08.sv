module t(input clk, input [31:0] w, x, input [7:0] m, output q, q2, q3, output [31:0] z);
 assign q = {31'b0, &w} < ~{31'b0, (x < w)}; assign q2 = {24'b0, m} < ~{31'b0, (x < w)}; assign q3 = w > ~{31'b0, x[0]}; assign z = ~{31'b0, x==w} / 3;
endmodule
