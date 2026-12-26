interface st; logic v,rd; logic [7:0] d; endinterface module p(st s[2], input [7:0] a,b); assign s[0].d=a; assign s[1].d=b; assign s[0].v=a[0]; assign s[1].v=b[0]; endmodule module q(st s, output [7:0] o); assign s.rd=s.v; assign o=s.rd?s.d:0; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
st s[2](); p u(s,a,b); wire [7:0] o[2]; genvar g; for(g=0;g<2;g++) q qq(s[g],o[g]); assign y={o[0],o[1]}; assign r={a[0]?a:8'd0,b[0]?b:8'd0};

endmodule
