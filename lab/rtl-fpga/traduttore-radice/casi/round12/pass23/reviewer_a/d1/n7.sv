//# n7
interface I; function automatic [7:0] f(input [7:0] n); casez (n) 8'b1???????: f = 8; 8'b01??????: f = 7; 8'b001?????: f = 6; default: f = 0; endcase endfunction localparam P = f(8'h45); logic [7:0] x; assign x = P; endinterface
module t(input clk, input [7:0] d, output logic [31:0] o); I i(); assign o = i.x ^ d; endmodule
