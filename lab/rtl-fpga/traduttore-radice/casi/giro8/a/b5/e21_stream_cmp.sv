module e21_stream_cmp(input clk, input [7:0] a, output reg [7:0] q); wire [7:0] r = {<<{a}}; wire [7:0] s = {<<4{a}}; always @(posedge clk) q <= r ^ s;
endmodule
