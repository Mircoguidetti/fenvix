module e1(input clk, input [7:0] a, output logic [7:0] q, r, s); typedef struct packed {logic [3:0] h, l;} t; t v; assign v = a; logic [7:0] n; always_ff @(posedge clk) n <= n + 1;
 always @(v.h) q = n; endmodule
