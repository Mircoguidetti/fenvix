module w02(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_comb begin for (int i=0;i<4;i++) begin t[i][3:0] = a[4*i +: 4]; t[i][7:4] = b[4*i +: 4]; end if (en) t[p] = 8'hff; y = t[2]; z = t[1]; end
endmodule
