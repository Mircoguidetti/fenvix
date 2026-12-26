//# n6
virtual class C #(parameter W = 8); static function automatic [7:0] f(input [W-1:0] n); casez (n) 8'b1???????: f = 8; 8'b01??????: f = 7; 8'b001?????: f = 6; default: f = 0; endcase endfunction endclass
module t(input clk, input [7:0] d, output logic [31:0] o); localparam P = C#(8)::f(8'h45); assign o = P ^ d; endmodule
