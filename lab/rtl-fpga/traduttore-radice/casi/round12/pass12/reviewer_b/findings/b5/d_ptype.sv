//T d_ptype
module d_ptype(input logic clk, rst_n, input logic [7:0] a, b, input logic [2:0] i, input logic s, output logic [7:0] y, output logic [15:0] z);
sub #(.T(logic [3:0])) u(clk,a[3:0],y[3:0]); sub #(.T(logic [15:0])) v(clk,{a,b},z); assign y[7:4]=0; endmodule module sub #(parameter type T=logic)(input clk, input T d, output T q); T r[2]; always_ff @(posedge clk) begin r[0]<=d; r[1]<=r[0]; end assign q=r[1]^T'($bits(T));
endmodule
