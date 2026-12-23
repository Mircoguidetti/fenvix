module untyped_one #(parameter INIT = '1) (input clk, input [4:0] a, output reg q, output reg [7:0] r, output reg [39:0] s, output reg [7:0] t, output reg [31:0] u);
 localparam P = '1; localparam Z = '0;
 always @(posedge clk) begin q <= a == P; r <= P; s <= P; t <= a & P; u <= INIT + Z; end
endmodule
