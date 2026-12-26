//C clk=2
module bb(input clk, input [3:0] d, output reg [3:0] q); parameter P = 1; always @(posedge clk) q <= d + P; endmodule
module ms(input clk, input [3:0] d, output [3:0] q, r, output [7:0] w); wire [3:0] t [2:0]; assign t[0] = d; for (genvar i = 0; i < 2; i++) begin : s bb #(i + 2) b(.clk, .d(t[i]), .q(t[i+1])); end assign q = t[2]; bb z(.clk(clk), .d(s[0].b.q ^ d), .q(r)); defparam z.P = 5; wire [3:0] h, l; assign {h, l} = {q, r} + {4'd1, 4'd2}; bb b0(clk, {h[1:0], l[3:2]}, w[7:4]), b1(clk, l, w[3:0]); endmodule
