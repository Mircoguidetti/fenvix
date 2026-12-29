module sub #(parameter int W=8, parameter type T=logic[W-1:0])(input logic clk, input T a, output T o); always_ff @(posedge clk) o<=a+T'(1); endmodule
module i1(input logic clk, input logic [7:0] a[2][3], output logic [7:0] q[2][3], output logic [5:0][7:0] p, output logic [7:0] sl[2], input logic [1:0] k);
 for (genvar i=0;i<2;i++) for (genvar j=0;j<3;j++) begin:g sub #(.W(8)) u(.clk,.a(a[i][j]),.o(q[i][j])); assign p[i*3+j]=q[1-i][2-j]; end
 always_comb sl = q[k[0]][0:1]; endmodule
