module gate_all(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  wire [7:0] w; and (w[0],a,b,c[0]); or (w[1],a,b); nand (w[2],a,b); nor(w[3],a,b); xor(w[4],a,b,c[1]); xnor(w[5],a,b,c[2]); not(w[6],a); buf(w[7],b); always @(posedge clk) q <= w;
endmodule

