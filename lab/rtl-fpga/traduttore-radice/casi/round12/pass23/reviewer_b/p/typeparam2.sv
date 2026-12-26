module c #(type T=logic [3:0], parameter int N=2)(input [7:0] x, output [31:0] o); T q; assign q=T'(x); assign o=32'(q)+$bits(T)*N; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] q; c #(.T(logic signed [5:0])) c2(a,q); assign y=q; assign r=32'({{26{a[5]}},a[5:0]}+32'd12);

endmodule
