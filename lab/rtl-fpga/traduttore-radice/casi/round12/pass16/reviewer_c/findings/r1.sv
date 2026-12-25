module r1(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 logic [7:0] n [5]; assign n[0] = d; for (genvar i=0;i<4;i++) assign n[i+1] = n[i] + a[8*i +: 8]; assign o = n[4];
endmodule
