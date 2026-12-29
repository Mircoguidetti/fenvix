module b3(input clk, input [3:0] d, output reg [3:0] t, output reg [3:0] q, output reg en, output [3:0] w); initial en = 0;
always @(posedge clk) begin t = d; en <= ~en; end assign w = en ? t : q; always @(posedge clk) q <= w; endmodule
