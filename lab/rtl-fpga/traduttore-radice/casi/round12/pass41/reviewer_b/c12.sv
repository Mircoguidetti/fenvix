module c12(input logic clk, input logic [7:0] a, b, c, output logic [7:0] o);
 function automatic logic [7:0] f(input logic [7:0] y); logic [7:0] z; z = y; if (a[0]) begin if (c[4]) return z; end else begin if (c[5]) return z; end z = z + 1; return z; endfunction
 always_comb begin o = b; if (c[0]) o = f(a); end
endmodule
