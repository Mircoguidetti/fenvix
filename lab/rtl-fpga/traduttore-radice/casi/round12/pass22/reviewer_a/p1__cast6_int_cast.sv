// cast6 int cast
module t(input [31:0] s, output [31:0] g,h, output [31:0] g1,h1, output [15:0] g2,h2, output [7:0] g3,h3);
 logic [7:0][7:0] v; assign v = {s,~s}; logic [63:0] w; assign w = {s,~s};
 assign g = int'(v >> 8); assign h = w >> 8;
 assign g1 = integer'(v >> 32); assign h1 = w >> 32;
 assign g2 = shortint'(v / 5); assign h2 = 16'(w / 5);
 assign g3 = byte'(v >> 60); assign h3 = w[63:60];
endmodule
