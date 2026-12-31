package p; class sat #(int W = 8, int V = 12); static function logic signed [W-1:0] f(logic signed [V-1:0] x); logic signed [V-1:0] hi = (1 <<< (W-1)) - 1; if (x > hi) return hi[W-1:0]; if (x < -hi - 1) return {1'b1, {(W-1){1'b0}}}; return x[W-1:0]; endfunction endclass
 typedef enum logic [2:0] {ADD, SUB, MAX, MIN, ABS, SHL, NOP} op_e; typedef struct packed {op_e op; logic [2:0] sh; logic en;} ins_t; endpackage
module t import p::*; #(parameter type T = logic signed [7:0], int L = 4)(input logic clk, input ins_t in, input T [L-1:0] a, b, output T [L-1:0] y, output logic [L-1:0] z);
 function automatic T alu(input T u, v, input ins_t k); case (k.op) inside ADD: return sat#(8, 9)::f(9'(u) + 9'(v)); SUB: return sat#(8, 9)::f(9'(u) - 9'(v)); [MAX:MIN]: return (u > v) ^ (k.op == MIN) ? u : v; ABS: return u < 0 ? sat#(8, 9)::f(-9'(u)) : u; SHL: return sat#(8, 16)::f(16'(u) <<< k.sh); default: return u; endcase endfunction
 always_ff @(posedge clk) foreach (y[i]) if (in.en) begin y[i] <= alu(a[i], b[i], in); z[i] <= alu(a[i], b[i], in) == '0; end
endmodule
