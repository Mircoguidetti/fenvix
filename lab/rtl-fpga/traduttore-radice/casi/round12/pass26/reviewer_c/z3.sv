module z3(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] y; always @(*) begin y = a; if (b[0]) y = b; end always @(posedge clk) q = y; always @(posedge clk) r = q; always @(posedge clk) s <= r;
endmodule
