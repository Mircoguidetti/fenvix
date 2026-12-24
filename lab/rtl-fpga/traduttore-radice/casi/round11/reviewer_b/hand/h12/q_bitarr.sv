//C clk=2
module q_bitarr(input clk, input we, input [3:0] a, input d, output q, output [15:0] all); reg m [0:15]; always @(posedge clk) if (we) m[a] <= d; assign q = m[~a]; genvar i; for (i = 0; i < 16; i++) assign all[i] = m[i]; endmodule
