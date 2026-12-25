module ff9(input clk, input [7:0] a, output logic [7:0] y, z); 
 logic [7:0] r; logic [7:0] t; initial begin r = 1; r <= 7; end initial t = r; initial z = 2; 
 always_ff @(posedge clk) begin y <= t + a; z <= z + r; end
endmodule
