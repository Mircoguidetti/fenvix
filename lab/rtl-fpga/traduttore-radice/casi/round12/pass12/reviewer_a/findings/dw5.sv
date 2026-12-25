module dw5(input clk, input [7:0] a, b, input [1:0] s, output [15:0] o, output logic [7:0] w, v, output logic signed [7:0] x);
 for (genvar g = 0; g < 2; g++) begin : G assign o[g*8 +: 8] = (a << g) / a; end
 function automatic [7:0] f(input [7:0] p, input [7:0] q); return p / q; endfunction
 always_ff @(posedge clk) w <= s[0] ? f(b, b) : f(a, b);
 always_comb begin v = 1; case (s) 0: v = f(a & 8'hff, a); 1: v = f(b, a); default: v = (s[1] ? a : b) / a; endcase end
 always_ff @(posedge clk) x <= $signed(a) / (s == 3 ? $signed(a) : 8'sd3);
endmodule
