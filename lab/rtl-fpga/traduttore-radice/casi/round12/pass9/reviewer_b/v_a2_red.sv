module t(input clk, input d, output logic x, n, a, o);
  logic r;
  always_ff @(posedge clk) begin r <= d;
    x <= ^(96'(r) | 96'h8000_0000_0000_0000_0000_0000);
    n <= ~^(96'(r) | 96'h8000_0000_0000_0000_0000_0000);
    a <= &(96'(r) | 96'hffff_ffff_ffff_ffff_ffff_fffe);
    o <= |(96'(r) & 96'h8000_0000_0000_0000_0000_0001); end
endmodule
