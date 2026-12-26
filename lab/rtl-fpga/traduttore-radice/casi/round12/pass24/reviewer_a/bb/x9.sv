`define W 8
package px; localparam int Z = 2; endpackage
module x9 import px::*; (input clk, input [`W-1:0] d, output logic [7:0] o, output e1); localparam int Y = Z + 1; function automatic int Zf(int Z); return Z * 2; endfunction assign e1 = Zf(4) != 8; assign o = d << Y; endmodule
