module t(input clk, input d, output logic x1); logic a; always_ff @(posedge clk) begin a<=d; x1 <= &(96'(a) | 96'hffff_ffff_ffff_ffff_ffff_fffe); end endmodule
