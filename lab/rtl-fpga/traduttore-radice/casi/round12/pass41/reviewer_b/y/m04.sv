module m04(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 function automatic logic [7:0] f(input logic [31:0] v, input logic [1:0] k); logic [7:0] u [4]; for (int i=0;i<4;i++) begin u[i] = 0; u[i][6:0] = v[8*i +: 7]; end if (k == 0) return u[1]; else if (k == 1) return u[2]; for (int i=1;i<4;i++) u[i] = u[i] + u[i-1]; return u[k]; endfunction always_comb begin y = 0; z = 0; case (s) 0: y = f(a,p); 1: z = f(b,q); 2: begin y = f(b,p); z = f(a,q); end default: ; endcase end
endmodule
