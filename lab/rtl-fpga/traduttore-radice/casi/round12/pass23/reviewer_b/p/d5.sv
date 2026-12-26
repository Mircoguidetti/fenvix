module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [3:0] X=9; generate case(X) inside 4'b1???: assign y=3; default: assign y=1; endcase endgenerate assign r=3;

endmodule
