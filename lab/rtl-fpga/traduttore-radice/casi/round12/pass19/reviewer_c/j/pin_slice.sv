module sub(input [3:0] sel, input [7:0] d, output reg [7:0] q); always_comb case (sel) 4'h0: q = d; 4'ha: q = ~d; default: q = 8'h55; endcase endmodule
module t(input [7:0] d, output [7:0] q);
wire [5:0] opts = 6'h2a;
sub u(.sel(opts[5:2]), .d(d), .q(q));
endmodule
