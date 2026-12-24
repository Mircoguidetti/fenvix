module lat(input en, input [7:0] d, output reg [7:0] q); initial q = 8'h5; always @(en or d) if (en) q = d; endmodule
module r2_latch(input clk, input [7:0] a, output [7:0] z, w, output reg [7:0] y);
 lat u(.en(1'b1), .d(8'h33), .q(z)); lat v(.en(1'b0), .d(a), .q(w)); always @(posedge clk) y <= z + a + w;
endmodule
