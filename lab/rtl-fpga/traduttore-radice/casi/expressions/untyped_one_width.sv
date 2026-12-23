module untyped_one_width(input clk, input [4:0] a, output reg [7:0] r);
 localparam P = '1;
 always @(posedge clk) begin r <= P; end
endmodule
