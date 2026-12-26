
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic [1:0] {A, B, C, D} t_t; t_t x, n; always_ff @(posedge clk) if (c) x <= A; else x <= n; always_comb case (x) A: n = B; B: n = a[0] ? C : B; C: n = D; default: n = A; endcase logic [1:0] z; always_ff @(posedge clk) z <= c ? 0 : z == 0 ? 1 : z == 1 ? (a[0] ? 2 : 1) : z == 2 ? 3 : 0; assign o = x; assign e = z;
endmodule
