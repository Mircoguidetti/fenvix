//T d_tdp
module d_tdp(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
reg [15:0] m[0:63]; reg [15:0] q1,q2; always @(posedge clk) begin if (s) m[a[5:0]]=z; q1<=m[a[5:0]]; end always @(posedge clk) begin q2<=m[b[5:0]]; end assign z=q1+q2, y=q2[7:0];
endmodule
