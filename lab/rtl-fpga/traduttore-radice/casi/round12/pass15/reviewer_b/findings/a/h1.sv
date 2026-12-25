`define FF(q,d) always_ff @(posedge clk) q <= d;
`define TWO(q,r,d) always @(posedge clk) begin q = d; end always @(posedge clk) begin r = q + d; end
`define SUMI(i,j) i + j
module t_k1(input clk, input [2:0] p, input [7:0] d, output logic [7:0] y); logic [7:0] m [8]; `FF(m[p+1],d) assign y = m[p]; endmodule
module t_k2(input clk, input [2:0] p, input [7:0] d, output logic [7:0] y, z); `TWO(y,z,d) endmodule
module t_k3(input clk, input [2:0] p, input [7:0] d, output logic [7:0] y); logic [7:0] m [8]; always_ff @(posedge clk) for (int i=0;i<1;i++) m[`SUMI(i,p)] <= d; assign y = m[p]; endmodule
module t_k4(input clk, input [2:0] p, input [7:0] d, output logic [7:0] y); logic [7:0] m [8]; always_ff @(posedge clk) for (int i=0;i<2;i++) m[`SUMI(i,p)] <= d; assign y = m[p]; endmodule
