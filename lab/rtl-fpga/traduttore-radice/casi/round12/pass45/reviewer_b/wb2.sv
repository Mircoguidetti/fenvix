module wb2(input clk, en, input [31:0] a, b, output logic [31:0] y, q);
 logic [31:0] z; function automatic logic [31:0] f(input logic [31:0] d); logic [15:0] r, q; r = 0; q = d[31:16]; for (int i = 0; i < 16; i++) begin {r, q} = {r, q} << 1; if (r >= d[15:0]) begin r -= d[15:0]; q[0] = 1; end end return {r, q}; endfunction
 always_ff @(posedge clk) if (en) q <= f(a); always_ff @(posedge clk) y <= f(b ^ q);
endmodule
