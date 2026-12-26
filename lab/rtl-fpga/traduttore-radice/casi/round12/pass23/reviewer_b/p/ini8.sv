module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] c; logic t; initial begin c=3; t=c[0]&c[1]; end wire [7:0] n=c+1; always_ff @(posedge clk) begin c<=n; if (n==8) t<=~t; end always_latch if (t) y=n; logic [7:0] c1=3; logic t1=1; logic [7:0] n1; assign n1=c1+1; always_ff @(posedge clk) begin c1<=n1; if(n1==8) t1<=~t1; end always_latch if (t1) r=n1;

endmodule
