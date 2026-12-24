//clk M1 clk=2
module M1(input clk, input s, input [7:0] a, b, input i, output logic [7:0] y); logic [7:0] t [0:1]; always_comb begin if (s) begin t[0] = a; t[1] = b; end else begin t[0] = b; t[1] = a; end y = t[i]; end endmodule
