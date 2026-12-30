module y05(input logic clk, input logic [1:0] s, p, q, input logic en, input logic [31:0] a, b, output logic [7:0] y, z);
 logic [7:0] t [4];
 always_comb begin for (int i=0;i<4;i++) begin if (a[i]) begin t[i] = 1; end if (!a[i]) t[i] = 2; end y = t[p]; z = t[1]; end
endmodule
