module tri1_net(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  tri1 w; tri0 z; supply1 s1; supply0 s0; always @(posedge clk) q <= {w, z, s1, s0};
endmodule

