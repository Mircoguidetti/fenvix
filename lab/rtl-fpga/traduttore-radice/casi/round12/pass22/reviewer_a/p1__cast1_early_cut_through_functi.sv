// cast1 early cut through function
module t(input [31:0] s, output [7:0] g,h, output [7:0] g1,h1, output [7:0] g2,h2, output [7:0] g3,h3);
 logic [3:0][7:0] v; assign v = s; logic [31:0] w; assign w = s;
 assign g = 8'(v[1:0] >> 4); assign h = w[11:4];
 assign g1 = 8'({v} >> 8); assign h1 = w[15:8];
 assign g2 = 8'(v > 32'd200); assign h2 = w > 200;
 assign g3 = 8'(v == 32'h100); assign h3 = {7'b0, w == 32'h100};
endmodule
