module _a(input [3:0] x, input [0:1] s, output [3:0] y); assign y = x + {s, s}; endmodule











module z12(input clk, input [7:0] a, output logic [15:0] o); logic [7:0] q; always_ff @(posedge clk) begin q <= a; {o[7:0], o[15:8]} <= {q, q + a}; o[3] <= ~q[3]; end endmodule








