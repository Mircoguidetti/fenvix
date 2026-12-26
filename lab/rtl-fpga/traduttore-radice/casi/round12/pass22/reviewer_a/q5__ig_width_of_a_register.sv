// ig width of a register
package bus8; localparam int WIDTH = 8; endpackage package bus16; localparam int WIDTH = 16; localparam int OTHER = 1; endpackage
module t import bus8::*, bus16::WIDTH;(input clk, input [15:0] a, output logic [15:0] g, h); logic [WIDTH-1:0] r; always_ff @(posedge clk) begin r <= a; h <= a; end assign g = r; endmodule
