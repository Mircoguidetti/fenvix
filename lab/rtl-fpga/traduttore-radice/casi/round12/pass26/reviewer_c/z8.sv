module z8(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] mem [0:255]; reg [7:0] ad; always @(posedge clk) begin if (a[0]) mem[b] = a; ad = b; q = mem[ad]; end assign r = mem[ad]; always @(negedge clk) s <= mem[a];
endmodule
