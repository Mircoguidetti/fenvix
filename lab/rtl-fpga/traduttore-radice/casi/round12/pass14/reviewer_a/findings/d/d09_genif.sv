module s #(parameter P=0)(input [7:0] a, output [7:0] b); if (P==0) assign b=a; else if (P==1) begin:g wire [7:0] x=a+1; assign b=x; end else case(P) 2: assign b=a<<1; default: assign b=~a; endcase endmodule
module t(input clk, input [7:0] d, output [7:0] o[4]); for (genvar i=0;i<4;i++) s #(i) u(d,o[i]); endmodule
