//# n10
module t(input clk, input [7:0] d, output logic [31:0] o); 
function automatic [7:0] f(input [7:0] n); casez (n) 8'b1???????: f = 8; 8'b01??????: f = 7; 8'b001?????: f = 6; default: f = 0; endcase endfunction
always_comb case (d) f(8'h45): o = 1; 9: o = 2; default: o = 3; endcase endmodule
