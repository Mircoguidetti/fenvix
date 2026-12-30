module t(input clk, rst_n, input [7:0] d, input v, output logic [7:0] q, output logic o, output logic [3:0] c);
// $past, $rose, assertions, cover and a sequence of states with an enum and next()
typedef enum logic [2:0] {A = 1, B = 2, C = 4} st_e; st_e s, n; 
always_comb begin n = s; unique case (s) A: if (v) n = B; B: n = d[0] ? C : A; C: if (!v) n = A; default: n = A; endcase end
always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= A; else s <= n;
always_ff @(posedge clk) begin q <= $past(d) + q; o <= $rose(s == B) | $fell(v); if (s inside {A, C} && $stable(d)) c <= c + 1; end
a1: assert property (@(posedge clk) disable iff (!rst_n) s == B |-> v || !v); c1: cover property (@(posedge clk) s == C);
endmodule
