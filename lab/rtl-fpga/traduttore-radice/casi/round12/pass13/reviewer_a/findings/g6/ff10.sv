module ff10(input clk, input [7:0] a, output logic [7:0] y, z); 
 logic [7:0] r = 4; initial r <= r + 1; logic d = 1; initial d <= 0; always @(posedge clk) begin y <= r; z <= d; end 
endmodule
