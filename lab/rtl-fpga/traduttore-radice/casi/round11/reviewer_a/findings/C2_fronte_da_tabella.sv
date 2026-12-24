module vc2(input clk, input [1:0] d, output reg [3:0] q); localparam logic [3:0] T [4] = '{2,4,3,1}; reg [1:0] p = 2; always @(posedge clk) p <= d; always @(posedge T[p][0]) q <= q + 1; endmodule
