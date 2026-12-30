module z3(input logic clk, input logic [1:0] s, input logic a, output logic [3:0][3:0] m); always_ff @(posedge clk) begin m[s][s] <= a; {m[0][3], m[1][2:1]} <= {s,a}; end endmodule
