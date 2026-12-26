module sub(input [3:0] sel, input [7:0] d, output reg [7:0] q); always_comb case (sel) 4'h0: q = d; 4'h2: q = ~d; default: q = 8'h55; endcase endmodule
module t(input [7:0] d, output [7:0] q);
wire [5:0] opts = 6'h2a;
sub u(.sel(opts[7:4]), .d(d), .q(q));
endmodule
