module st_fn_no_args(input clk, input [7:0] a, output logic [7:0] y); function [7:0] f(input dummy); f = ~a; endfunction always @* y = f(1'b0); endmodule
