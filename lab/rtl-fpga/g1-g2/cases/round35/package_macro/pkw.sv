`ifndef WID
`define WID 8
`endif
package pw; localparam int WID = `WID; endpackage
module pkw(input clk, output reg [7:0] q); initial q = pw::WID; always @(posedge clk) q <= q + 1; endmodule
