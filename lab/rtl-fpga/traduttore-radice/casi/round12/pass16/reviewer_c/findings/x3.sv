module x3(input clk, input en, input rst_n, input [31:0] a, input [7:0] d, output logic [7:0] o);
 always_comb case (a[3:0]) 4'b1???: o = 1; 4'b01xx: o = 2; default: o = d; endcase
endmodule
