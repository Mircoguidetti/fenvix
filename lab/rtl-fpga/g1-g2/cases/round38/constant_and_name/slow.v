`define WIDTH_TAG 8'd7
`define VERSION {"ID", 128'h00000000000000000000000000000001, `WIDTH_TAG, SUB}
module slow(input clk, input [7:0] d, output reg [7:0] q, output reg [7:0] v);
  localparam [7:0] SUB = 8'd1;
  localparam [159:0] VER = `VERSION;
  initial q = 8'd0;
  initial v = 8'd0;
  always @(posedge clk) begin q <= q + d; v <= v ^ VER[7:0] ^ VER[151:144]; end
endmodule
