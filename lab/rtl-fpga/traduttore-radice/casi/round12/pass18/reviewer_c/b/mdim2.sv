module t(input clk, input [0:3][7:0] a, input [1:0] i, input [7:0] d, output logic [0:3][7:0] o, output [15:0] p);
 always_ff @(posedge clk) begin o <= a; o[i] <= d; o[i][3:0] <= ~d[3:0]; end assign p = a[1:2]; endmodule
