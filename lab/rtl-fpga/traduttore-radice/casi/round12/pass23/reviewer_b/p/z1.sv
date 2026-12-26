package p; localparam logic [7:0] P=8'b1???_0001; typedef enum logic [7:0] {OP=8'b01??_????} e; endpackage
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
always_comb casez(a) p::P: y=1; p::OP: y=2; default: y=3; endcase assign r=a[7]&&a[3:0]==1?1:a[7:6]==1?2:3;

endmodule
