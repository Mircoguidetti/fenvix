module t(input clk, input en, input f, input [7:0] a, input [31:0] b, output logic [7:0] o, output logic [7:0] o2);
typedef enum logic [1:0] {A=0, B=1, C=2} st_t; st_t s = B, n = B; always_ff @(posedge clk) s <= n; always_comb case (s) A: n = en ? B : A; B: n = f ? C : B; default: n = A; endcase wire busy = n == B; always_ff @(negedge busy) o <= o + 1; assign o2 = s;
endmodule
