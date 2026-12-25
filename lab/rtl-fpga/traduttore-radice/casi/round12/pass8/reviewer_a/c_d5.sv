module d5(input clk, input [2:0] i, input [7:0] d, input [3:0] we, output logic [7:0] y, z);
 logic [7:0] t; always_comb begin if (we[0]) begin t = d; y = t; end else begin y = d ^ 8'h1; t = 3; end z = t; end
endmodule
