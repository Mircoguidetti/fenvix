module x3 #(parameter int D=0)(input clk, input [7:0] a, output logic y, output logic [7:0] z);
 wire [7:0] k0 = 8'h5a; 
 assign y = (D != 0) && (a / 8'(D) > k0);
 always_ff @(posedge clk) z <= a;
endmodule
