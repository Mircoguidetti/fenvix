module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic [7:0] m; logic [3:0] v;} s; localparam s P='{8'b1???_0001,4'd3}; always_comb casez(a) P.m: y=P.v; default: y=0; endcase assign r=a[7]&&a[3:0]==1?3:0;

endmodule
