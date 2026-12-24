module a30_string_cat(input clk, input [7:0] d, output reg [31:0] q, output reg e);
parameter S = "AB"; always @(posedge clk) begin q <= {S, d}; e <= ({d, 8'h42} == S); end
endmodule
