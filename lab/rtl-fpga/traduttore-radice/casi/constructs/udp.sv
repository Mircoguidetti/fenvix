module udp(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire w; udp_u u(w, a, b, c[0]); always @(posedge clk) q <= w;
endmodule
primitive udp_u(output y, input s, input x, input z); table 0 1 ? : 1; 0 0 ? : 0; 1 ? 1 : 1; 1 ? 0 : 0; endtable endprimitive
