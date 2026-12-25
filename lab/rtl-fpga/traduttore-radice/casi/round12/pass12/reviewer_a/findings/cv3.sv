module cv3(input clk, input [3:0] a, output logic [3:0] y, output logic [3:0] n);
 logic [3:0] r3, r0; initial r3 = r0 ^ 2; always @(posedge clk) r0 <= a; wire [3:0] w = r3 + 4'd3; wire c0 = w == 0; always @(c0) y = r3; 
endmodule
