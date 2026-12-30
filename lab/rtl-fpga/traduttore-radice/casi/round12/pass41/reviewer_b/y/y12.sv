module y12(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 function automatic logic [7:0] g(input logic [31:0] v, input logic [1:0] m); logic [7:0] u [4]; case (m) 0: return 0; 1: for (int i=0;i<4;i++) u[i] = v[8*i +: 8]; 2: for (int i=0;i<4;i++) u[i] = v[31-8*i -: 8]; default: return 8'hff; endcase u[0] = u[v[1:0]]; return u[0] ^ u[3]; endfunction always_comb begin y = '0; if (en) y = g(a, s); z = g(b, p); end
endmodule
