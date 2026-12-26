module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
function automatic logic [7:0] f(input int w); f=0; for(int k=0;k<10;k+=w) f[k+:4]=4'hf; endfunction localparam logic [7:0] K=f(5); assign y=K; assign r=8'hef;

endmodule
