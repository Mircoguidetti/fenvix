// top=t clocks=clk=2
module t(input clk, input signed [7:0] a, b, input [7:0] u, input [3:0] sh, output logic signed [15:0] m, output logic [15:0] mu, output logic signed [7:0] dv, md, output logic [8:0] c, output logic signed [31:0] acc, output logic [7:0] ar, output logic lt, output logic [63:0] big, output logic signed [40:0] w);
 assign m=a*b; assign mu=a*u; assign dv=b==0?0:a/b; assign md=b==0?0:a%b; assign c=a+b+u; assign ar=(a>>>sh)|(u>>>sh); assign lt=a<u; assign w={a,b}*signed'(33'h1ffffffff)-u;
 always_ff @(posedge clk) begin acc<=acc+a*b-(a<<<2)+(b>>>1); big<={big[62:0],^{a,b}}*3+{a,b,u}; end
endmodule
