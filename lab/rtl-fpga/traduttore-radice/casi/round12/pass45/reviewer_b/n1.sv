module n1(input clk, rst_n, input [3:0] v, input [3:0][7:0] d, output logic [7:0] q0, q1, input [1:0] s);
 // static function called from two clocked processes, returning part of a swap
 function automatic logic [15:0] mm(input logic [3:0][7:0] x, input logic [3:0] v); logic [7:0] a, b; {a, b} = '1; for (int i = 0; i < 4; i++) if (v[i]) begin if (x[i] < a) {a, b} = {x[i], a}; else if (x[i] < b) b = x[i]; end return {a, b}; endfunction
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q0 <= 0; else q0 <= mm(d, v) >> 8;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) q1 <= 0; else if (s[0]) q1 <= 8'(mm(d, ~v)) + q0;
endmodule
