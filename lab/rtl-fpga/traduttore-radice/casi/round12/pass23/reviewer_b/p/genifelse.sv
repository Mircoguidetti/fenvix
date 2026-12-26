module c #(parameter W=8, parameter bit S=0)(input [W-1:0] a, output [W-1:0] o); if (W>4) begin:g if (S) begin:h assign o=~a; end else assign o=a; end else begin:g assign o=a+1; end endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [7:0] p,q; wire [2:0] s; c u(a,p); c #(.S(1)) v(a,q); c #(3) x(a[2:0],s); assign y={p,q,s}; assign r={a,~a,3'(a+1)};

endmodule
