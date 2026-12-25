module cv1(input clk, input [3:0] a, output logic [3:0] y);
 logic [3:0] r0, r3; initial r3 = r0 ^ 2; wire c0 = r3 == 0; always @(posedge clk) r0 <= r0 + 1; always @(c0) y = r3;
endmodule
