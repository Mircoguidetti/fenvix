module t(input clk, input d, input [95:0] w, output logic x1,x2,x3,x4,x5,x6); logic a; always_ff @(posedge clk) begin a<=d;
 x1 <= ^(96'(a) | 96'h8000_0000_0000_0000_0000_0000); x2 <= ~^(96'(a) | 96'h8000_0000_0000_0000_0000_0000); x3 <= &(96'(a) | 96'hffff_ffff_ffff_ffff_ffff_fffe);
 x4 <= ^(96'(a)); x5 <= |(96'(a) & 96'h8000_0000_0000_0000_0000_0001); x6 <= &(96'(a) | w); end
endmodule
