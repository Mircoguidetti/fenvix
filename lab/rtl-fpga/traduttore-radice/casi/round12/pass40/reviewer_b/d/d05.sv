// chain with first bits wired, others registers, gated clock
module d05(input clk, en, rst_n, input [7:0] d, input [2:0] s, output logic [7:0] q, output logic [31:0] all, output logic t);
 logic l; always_latch if (!clk) l=en; wire g=clk&l; logic [4:0][7:0] p; assign p[0]=d^{8{l}}; logic [8:0] sh; assign sh[0]=^d; assign sh[1]=sh[8]^sh[0];
 always_ff @(posedge g or negedge rst_n) if(!rst_n) p[4:1]<='1; else p[4:1]<=p[3:0]; always_ff @(posedge clk) if (s[0]) sh[8:2]<=sh[7:1];
 assign q=p[s]; assign all=p[4:1]; assign t=sh[8];
endmodule
