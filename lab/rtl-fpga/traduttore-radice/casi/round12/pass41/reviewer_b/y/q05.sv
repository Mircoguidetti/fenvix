module q05(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 logic [7:0] st [5]; logic [2:0] sp; always_comb begin sp = 0; for (int i=0;i<5;i++) st[i] = '0; for (int i=0;i<4;i++) if (a[i]) begin st[sp] = b[8*i +: 8]; sp = sp + 1; end else if (sp != 0) begin sp = sp - 1; end y = sp == 0 ? 0 : st[sp-1]; z = 8'(sp); end
endmodule
