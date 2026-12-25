module h03(input clk, input [7:0] a, b, output logic [7:0] y, z);
 logic [7:0] t, t_1;
 always @(posedge clk) begin t = a + 1; t_1 <= t ^ b; end
 always @(posedge clk) y <= t;
 always @(posedge clk) z <= t_1;
endmodule
