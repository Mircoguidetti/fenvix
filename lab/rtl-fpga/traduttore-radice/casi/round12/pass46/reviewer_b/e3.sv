module e3 (input clk, input [7:0] a, b, output logic [7:0] q, r, s, output logic [7:0] t);
  logic [7:0] g; function automatic [7:0] f(input [7:0] x); return x ^ g; endfunction
  always_ff @(posedge clk) g <= b; always @(a) q = f(a); always @* r = f(a); assign s = f(a); always_comb t = f(a);
endmodule
