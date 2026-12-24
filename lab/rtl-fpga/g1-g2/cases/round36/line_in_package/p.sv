`define UID (`__LINE__ * 10)
package ids;
  localparam int ID_A = `UID;
  localparam int ID_B = `UID;
endpackage
module c(input wire clk, input wire [7:0] d, output reg [7:0] q);
  always @(posedge clk) q <= d + 8'(ids::ID_A);
endmodule
