// na2 nonansi signed on port only
module sub(a, q); input signed [7:0] a; output [7:0] q; wire [7:0] a; reg [7:0] q; always @* q = a >>> 1; endmodule
module t(input [7:0] a, output [7:0] g, h); sub u(a, g); assign h = {a[7], a[7:1]}; endmodule
