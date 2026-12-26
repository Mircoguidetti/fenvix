module c #(parameter M=0)(output [7:0] o); generate case(M) 0,1: assign o=1; 4'hf: assign o=2; -1: assign o=3; default: assign o=4; endcase endgenerate endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] p,q,s,u; c #(1) c1(p); c #(15) c2(q); c #(-1) c3(s); c #(2'd3) c4(u); assign y={p,q,s,u}; assign r=32'h01020304;

endmodule
