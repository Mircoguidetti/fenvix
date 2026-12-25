module leaf #(parameter int ID=0, type T=logic [7:0])(input clk, input T x, output T y); T st; T sh [4]; always_ff @(posedge clk) begin st <= x + T'(ID); for (int k=3;k>0;k--) sh[k] <= sh[k-1]; sh[0] <= st; end assign y = sh[3]; endmodule
module c1(input clk, input [7:0] a, input [15:0] b, output [7:0] y0, output [15:0] y1, output logic [15:0] peek, output logic [7:0] sum);
 leaf #(3) l0(clk, a, y0); leaf #(.ID(300), .T(logic [15:0])) l1(clk, b, y1);
 always_ff @(posedge clk) begin peek <= l1.st ^ {l0.sh[1], l0.st}; sum <= sum + l0.sh[peek[1:0]]; end
endmodule
