// round 35 (HIGH, API specialist): \ar[9] beside the array ar, in a module with two versions of different sizes
module nv_ff(input C, input D, output reg Q); initial Q = 0; always @(posedge C) Q <= D; endmodule
module nv_m #(parameter N=2)(input clk, input d, output q);
  nv_ff ar [N-1:0] (.C(clk), .D(d), .Q());
  nv_ff \ar[9] (.C(clk), .D(d), .Q(q));
endmodule
module nmv(input clk, input d, output reg [1:0] q);
  wire a, b; nv_m #(2) u0(clk, d, a); nv_m #(3) u1(clk, a, b);
  initial q = 0; always @(posedge clk) q <= {a, b};
endmodule
