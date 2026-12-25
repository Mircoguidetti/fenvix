module h04(input clk, input [7:0] a, b, output logic [7:0] y, z);
 logic [7:0] t, u;
 always @(posedge clk) begin t = a + 1; u <= t ^ b; end
 always @(posedge clk) y <= t;
 always @(posedge clk) z <= u;
endmodule
