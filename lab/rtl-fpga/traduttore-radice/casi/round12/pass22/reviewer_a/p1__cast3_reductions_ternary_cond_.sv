// cast3 reductions / ternary cond / logical
module t(input [31:0] s, output [7:0] g,h, output [7:0] g1,h1, output [7:0] g2,h2, output [7:0] g3,h3, output [7:0] g4,h4);
 logic [3:0][7:0] v; assign v = s; logic [31:0] w; assign w = s;
 assign g = 8'(v ? 8'd3 : 8'd5); assign h = w != 0 ? 3 : 5;
 assign g1 = 8'(^v); assign h1 = ^w;
 assign g2 = 8'(!v); assign h2 = w == 0;
 assign g3 = 8'(|(v >> 9)); assign h3 = |(w >> 9);
 assign g4 = 8'(v ** 2); assign h4 = w[7:0] * w[7:0];
endmodule
