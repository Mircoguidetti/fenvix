module c13(input logic clk, input logic [7:0] a, b, c, input logic [1:0] p, output logic [7:0] o);
 typedef logic [7:0] v_t [4]; logic [7:0] m [4];
 function automatic logic [7:0] f(input logic [7:0] y, input logic [1:0] i); logic [7:0] z [4]; z = '{y, y+8'd1, y+8'd2, y+8'd3}; if (a[0]) begin if (c[4]) return z[i]; end else begin if (c[5]) return z[1]; end z[i] = z[2]; return z[3]; endfunction
 always_comb begin o = b; if (c[0]) o = f(a, p); end
endmodule
