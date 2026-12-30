module y03(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_comb begin case (s) 0: t = '{a[7:0],a[15:8],b[7:0],b[15:8]}; 1: for (int i=0;i<4;i++) t[i] = a[8*i +: 8]; 2: begin t[0]=1; t[1]=2; t[3]=4; t[2]=3; end default: t = '{4{b[7:0]}}; endcase t[p][q] = 1'b1; y = t[q]; z = t[2]; end
endmodule
