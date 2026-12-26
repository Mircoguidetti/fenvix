// cast4 bigger casts of small dims
module t(input [31:0] s, output [15:0] g,h, output [15:0] g1,h1, output [15:0] g2,h2, output [39:0] g3,h3, output [11:0] g4,h4);
 logic [1:0][3:0] v; assign v = s[7:0]; logic [7:0] w; assign w = s[7:0];
 assign g = 16'(v + v); assign h = 9'(w) + w;
 assign g1 = 16'(~v); assign h1 = {8'hff, ~w};
 assign g2 = 16'(v * 8'd200); assign h2 = 16'(w) * 200;
 assign g3 = 40'(-v); assign h3 = -40'(w);
 assign g4 = 12'(v << 4); assign h4 = {w, 4'b0};
endmodule
