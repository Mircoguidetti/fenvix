module b34_ansi_inout(input clk, input oe, input [3:0] d, inout [3:0] p, output reg [3:0] q);
assign p = oe ? d : 4'bz; always @(posedge clk) q <= p;
endmodule
