package p; typedef enum logic [1:0] {A, B, C} st; localparam st INIT = B; function st nx(st s); case (s) A: return B; B: return C; default: return A; endcase endfunction endpackage
module t import p::*; (input clk, input rst_n, output st s, output logic o); always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= INIT; else s <= nx(s); assign o = s == C; endmodule
