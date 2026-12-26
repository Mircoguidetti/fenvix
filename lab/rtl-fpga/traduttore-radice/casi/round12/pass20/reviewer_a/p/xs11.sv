
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
typedef enum logic [1:0] {IDLE, RUN, DONE} st; st s1, n1; always_ff @(posedge clk) if (b[7]) s1 <= IDLE; else s1 <= n1; always_comb begin n1 = s1; unique case (s1) IDLE: if (a[0]) n1 = RUN; RUN: if (a[1]) n1 = DONE; DONE: n1 = IDLE; endcase end assign o = s1; logic [1:0] z; always_ff @(posedge clk) z <= b[7] ? 0 : z == 0 ? (a[0] ? 1 : 0) : z == 1 ? (a[1] ? 2 : 1) : z == 2 ? 0 : z; assign e = z;
endmodule
