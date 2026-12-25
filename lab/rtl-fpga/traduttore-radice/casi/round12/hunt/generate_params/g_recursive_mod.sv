module orx #(parameter W = 8)(input [W-1:0] a, output y); generate if (W == 1) assign y = a[0]; else begin wire l, h; orx #(W/2) u(a[W/2-1:0], l); orx #(W-W/2) v(a[W-1:W/2], h); assign y = l ^ (h & a[0]); end endgenerate endmodule
module g_recursive_mod(input clk, input [12:0] a, output y); orx #(13) u(a, y); endmodule
