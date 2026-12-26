//C clk=2
module src(input clk, input d, output logic v); always_ff @(posedge clk) v <= d; endmodule
module sub(input clk, input logic en = 1'b1, input [7:0] a, output logic [7:0] q); always_ff @(posedge clk) if (en) q <= a; endmodule
module f2(input clk, input g, input [7:0] a, output [7:0] y, z);
 wire v, w; src s1(clk, a[0], v); src s2(clk, a[1], w); sub m1(.clk, .en(v), .a, .q(y)); sub m2(.clk, .en(w & g), .a, .q(z));
endmodule
