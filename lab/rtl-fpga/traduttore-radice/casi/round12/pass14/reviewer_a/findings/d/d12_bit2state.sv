module t(input clk, input [7:0] d, output bit [7:0] o, output byte b, output shortint s); always_ff @(posedge clk) begin o <= d; b <= d + b; s <= s - byte'(d); end endmodule
