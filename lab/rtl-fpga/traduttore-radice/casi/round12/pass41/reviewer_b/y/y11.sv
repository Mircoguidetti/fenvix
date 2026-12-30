module y11(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 function automatic logic [7:0] med(input logic [31:0] v, input logic byp); logic [7:0] u [4]; logic [7:0] x; if (byp) return v[7:0]; for (int i=0;i<4;i++) u[i] = v[8*i +: 8]; for (int i=0;i<3;i++) for (int j=0;j<3-i;j++) if (u[j] > u[j+1]) begin x = u[j]; u[j] = u[j+1]; u[j+1] = x; end return u[1]; endfunction always_comb begin y = '0; if (en) y = med(a, s[0]); z = med(b, s[1]); end
endmodule
