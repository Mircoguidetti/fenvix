//# n4
package p; function automatic [7:0] f(input [7:0] n); casez (n) 8'b1???????: f = 8; 8'b01??????: f = 7; 8'b001?????: f = 6; default: f = 0; endcase endfunction endpackage
module t(input clk, input [7:0] d, output logic [31:0] o); localparam P = p::f(8'h45); assign o = P ^ d; endmodule
