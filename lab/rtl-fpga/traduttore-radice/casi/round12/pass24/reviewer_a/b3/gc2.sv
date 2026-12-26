module gc2 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [31:0] o, output e1, e2, e3, e4, e5);
typedef logic [15:0] t16;
if (U + t16'(S >>> 2) == 16) assign e1 = 0; else assign e1 = 1;
if (U + t16'(S % 5) == 19) assign e2 = 0; else assign e2 = 1;
case (U + 16'(S >>> 2)) 16: assign e3 = 0; default: assign e3 = 1; endcase
case (1'b1) U + 16'(S >>> 2) == 16: assign e4 = 0; default: assign e4 = 1; endcase
if ((U + 16'(S >>> 2)) > 100 || U < 3) assign e5 = 1; else assign e5 = 0;
assign o = d;
endmodule
