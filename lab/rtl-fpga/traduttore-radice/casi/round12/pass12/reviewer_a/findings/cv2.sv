module cv2(input clk, input [3:0] a, output logic [3:0] y, output logic [3:0] n);
 logic [3:0] r3; initial r3 = 2; wire c0 = r3 == 13; wire c1 = ~c0; always @(c0) y = r3; always_ff @(negedge c0) n <= n + 1; 
endmodule
