module e20_tern_eqx(input clk, input [3:0] a, output reg [3:0] q); wire [3:0] c = (a[1] === 1'bx) ? 4'd0 : a; always @(posedge clk) if (a[0] === 1'b1) q <= c; else if (^a === 1'bx) q <= 0; else q <= ~c;
endmodule
