//T d_byt
module d_byt(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
byte p; shortint q; int unsigned r; longint t; always_comb begin p=a; q=p; r=q; t=signed'(r); y=t[33:26]; z=q*3; end
endmodule
