module cc(output o); assign o = 1; endmodule
module cz(input [3:0] x, output o); assign o = x[0] & !x[0]; endmodule
module t(input clk, input [3:0] a, d, output reg [3:0] q, output y);
wire z = 0; wire w2 = a[1] & !a[1]; reg [3:0] mm [0:3];
logic w; always_comb case (a) default: w = 1; endcase
assign y = ^w;
always @(w) begin mm[a[1:0]] = 7; q <= mm[1]; end
endmodule
