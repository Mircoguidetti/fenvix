module y08(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_comb begin t = '{default:0}; for (int i=0;i<4;i++) if (a[i]) begin if (b[i]) break; end else begin if (b[i+4]) break; t[i] = a[8*i +: 8]; end t[p] = t[q]; y = t[s]; z = t[1]; end
endmodule
