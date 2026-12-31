// jumps in constant conditions
module n09 #(parameter EN = 1)(input logic clk, input logic [7:0] a, output logic [3:0] f, output logic [7:0] y);
  function automatic logic [3:0] first(input logic [7:0] v); for (int i = 0; i < 8; i++) begin if (EN == 1 || v[i]) begin if (v[i]) return 4'(i); else continue; end else break; end return 4'd8; endfunction
  always_ff @(posedge clk) begin f <= first(a); y <= 0; for (int i = 0; i < 8; i++) begin if (i >= 6) begin y[i] <= a[0]; end else if (a[i]) break; else y[i] <= 1; end end
endmodule
