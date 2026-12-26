module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(int n); int k; f=0; k=n; while(k<n+3) begin {f[k]}=1; k=k+1; end endfunction localparam logic [7:0] K=f(7); assign y=K; assign r=128;

endmodule
