module d6(input clk, input [2:0] i, input [7:0] d, input [3:0] we, output logic [7:0] y, z);
 logic [7:0] t; always_comb begin y = 0; case (we[1:0]) 0: begin t = d; y = t; end 1: begin y = t; t = 1; end 2: t = 2; 3: t = 9; endcase z = t; end
endmodule
