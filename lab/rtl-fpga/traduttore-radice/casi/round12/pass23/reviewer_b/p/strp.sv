module c #(parameter MODE="FAST", parameter string S="ab")(output [31:0] o); generate if (MODE=="FAST") assign o=1; else if (MODE=="SLOW ") assign o=2; else if (S=="ab") assign o=3; else assign o=4; endgenerate endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [31:0] p,q,s,u; c c1(p); c #("SLOW") c2(q); c #("SLOW","abc") c3(s); c #(.MODE(1)) c4(u); logic [31:0] st="AB"; assign y={p[7:0],q[7:0],s[7:0],u[7:0],st}; assign r={8'd1,8'd3,8'd4,8'd3,32'h4142};

endmodule
