module s01(input clk, input [7:0] a, b, output logic [7:0] o, p, q);
 function [7:0] cnt(input [7:0] x); static logic [7:0] k = 3; k = k + x; cnt = k; endfunction
 function automatic logic [7:0] rd(input [1:0] i); return a ^ (b << i); endfunction
 always_ff @(posedge clk) o <= cnt(a);
 always_comb p = rd(b[1:0]);
 always_ff @(posedge clk) begin logic [7:0] t; {t, q} <= {q, a} + {8'd0, b}; end
endmodule
