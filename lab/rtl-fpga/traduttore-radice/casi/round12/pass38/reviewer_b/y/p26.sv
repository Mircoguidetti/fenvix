module p26(input clk, input rst, input v, e, input [7:0] a, b, input [3:0][7:0] d, input [1:0] i, j, input [15:0] x, y, output logic [7:0] q, output logic [15:0] r);
typedef enum logic [1:0] {I, R, D} s_t; s_t s, n; always_comb begin n = s; case (s) I: if (v) n = R; R: if (32'(x) * y == 32'h9c41) n = D; D: n = I; endcase end always_ff @(posedge clk or posedge rst) if (rst) s <= I; else s <= n; assign q = s; assign r = (s == D);
endmodule
