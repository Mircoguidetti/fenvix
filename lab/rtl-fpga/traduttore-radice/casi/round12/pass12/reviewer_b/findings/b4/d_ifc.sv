//T d_ifc
module d_ifc(input logic clk, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [7:0] z);
always_ff @(posedge clk) begin if (a/a) y <= b; else y <= 7; case (b/b) 1: z <= 1; default: z <= 9; endcase end
endmodule
