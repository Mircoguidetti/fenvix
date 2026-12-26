//# n11
module c #(parameter A = 1)(input [7:0] d, output [31:0] o); assign o = d + A; endmodule
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [7:0] f(input [7:0] n); casez (n) 8'b1???????: f = 8; 8'b01??????: f = 7; 8'b001?????: f = 6; default: f = 0; endcase endfunction
c #(f(8'h45)) u(d, o); endmodule
