// cast5 type cast struct
module t(input [31:0] s, output [15:0] g,h, output [15:0] g1,h1, output [15:0] g2,h2, output [3:0] g3,h3);
 typedef struct packed {logic [7:0] a; logic [7:0] b;} p_t; typedef logic [3:0] n_t; typedef enum logic [3:0] {A,B,C} e_t; typedef logic [1:0][7:0] q_t;
 logic [1:0][15:0] v; assign v = s; logic [31:0] w; assign w = s;
 assign g = p_t'(v >> 4); assign h = w >> 4;
 assign g1 = p_t'(v[0] + v[1]); assign h1 = w[15:0] + w[31:16];
 assign g2 = q_t'(v / 3); assign h2 = 16'(w / 3);
 assign g3 = e_t'(v >> 18); assign h3 = w[21:18];
endmodule
