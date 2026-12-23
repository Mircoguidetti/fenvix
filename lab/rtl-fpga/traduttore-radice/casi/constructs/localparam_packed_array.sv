module localparam_packed_array(input clk, input rst, input a, input b, input [3:0] c, input [7:0] d, input signed [7:0] e, input [1:0] i, output reg [15:0] q);
  localparam logic [3:0][7:0] T = '{8'h11, 8'h22, 8'h33, 8'h44}; always @(posedge clk) q <= T[i];
endmodule

