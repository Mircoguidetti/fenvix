module m #(parameter string S="add", parameter real F=1.5)(input [7:0] a,b, output [7:0] o); localparam int K=int'(F*4); if (S=="add") assign o=a+b+K; else if (S[0]=="s") assign o=a-b-K; else assign o=K; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] p,q,s; m u(a,b,p); m #("sub",2.6) v(a,b,q); m #(.S("x"),.F(0.4)) x(a,b,s); assign y={p,q,s}; assign r={8'(a+b+6),8'(a-b-10),8'd2};

endmodule
