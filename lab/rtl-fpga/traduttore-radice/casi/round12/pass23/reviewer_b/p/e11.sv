module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {int w; int n;} c_t; localparam c_t C='{w:8,n:9}; function automatic logic [7:0] f(int n); f=0; f[n]=1; endfunction localparam K=f(C.n), L=f(C.w-1); assign y={K,L}; assign r=16'h0080;

endmodule
