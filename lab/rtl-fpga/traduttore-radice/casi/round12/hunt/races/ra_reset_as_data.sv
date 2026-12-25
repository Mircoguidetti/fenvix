module ra_reset_as_data(input clk, rst_n, input [7:0] a, output logic [7:0] q); wire [7:0] w = rst_n ? a : 8'h55; always_ff @(posedge clk or negedge rst_n) q <= w; endmodule
