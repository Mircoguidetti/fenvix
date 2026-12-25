module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); parameter N=8; logic [7:0] m[N]; always_ff @(posedge clk) if (p==1) m[N<<1] <= d; else m[p]<=d+1; assign o=m[p]; endmodule
