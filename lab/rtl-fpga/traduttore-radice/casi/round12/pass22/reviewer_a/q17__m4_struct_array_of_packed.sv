// m4 struct array of packed
module t(input [31:0] s, input [1:0] i, output logic [31:0] g, h); typedef struct packed {logic [2:0] a; logic [4:0] b;} e_t; e_t [3:0] q; assign q = s; always_comb begin g = q[i].b; g[31:29] = q[3 - i].a; end always_comb begin h = 5'(s >> (8 * i)); h[31:29] = 3'(s >> (8 * (3 - i) + 5)); end endmodule
