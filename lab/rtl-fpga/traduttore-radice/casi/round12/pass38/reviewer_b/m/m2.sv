module m2(input clk, input in, input [7:0] a, b, output logic [2:0][7:0] p, output logic [7:0] c);
 typedef struct packed { logic v; logic [7:0] d; } s_t; s_t s; 
 assign s.d = a ^ b; always_ff @(posedge clk) begin s.v <= in; c <= s.v ? s.d : c + 1; end
 always_comb p[0] = s.d; for (genvar g = 1; g < 3; g++) always_ff @(posedge clk) if (s.v) p[g] <= p[g-1];
endmodule
