//# i6
module t(input clk, input [7:0] a, output logic [7:0] o);
typedef enum logic [2:0] {A=1,B=3,C=6} e_t; e_t e = B; e_t n;
always_comb begin n = e; unique case (e) A: if (a[0]) n = B; B: if (a[1]) n = C; C: n = A; default: n = A; endcase end
always_ff @(posedge clk) e <= n; assign o = {e, n, e.next() == A, 1'b0}; endmodule
