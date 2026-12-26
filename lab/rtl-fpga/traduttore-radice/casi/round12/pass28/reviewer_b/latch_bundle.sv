module latch_bundle(input clk, en, input [3:0] d, output [4:0] o);
logic [3:0] l; always_latch if (!clk && en) l = d;
wire [4:0] s = {l, en};
assign o = s;
endmodule
