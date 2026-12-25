module os_random(input clk, output logic [31:0] q); always @(posedge clk) q <= $random; endmodule
