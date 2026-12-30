module r04(input logic clk, input logic [1:0] m, input logic [63:0] a, b, output logic [63:0] y); always_comb begin y = '0; unique case (m) 0: for (int i=0;i<8;i++) y[i*8 +: 8] = a[i*8 +: 8] + b[i*8 +: 8]; 1: for (int i=0;i<4;i++) y[i*16 +: 16] = a[i*16 +: 16] + b[i*16 +: 16]; 2: for (int i=0;i<2;i++) y[i*32 +: 32] = a[i*32 +: 32] + b[i*32 +: 32]; 3: y = a + b; endcase end
endmodule
