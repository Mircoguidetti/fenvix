//C clk=2
module u2(input clk, input en, input [5:0] d, e, output [5:0] o, output p);
 reg [5:0] m, q3; always_latch if (~clk) m = d+1; always_latch if (clk) q3 = m; wire [3:1] k; assign k[1] = d<q3; assign k[3]=k[2]; assign k[2]=k[1]; reg s = 0; always @(posedge clk) s <= k[3]; reg [5:0] q4 = 0; always @(posedge s) q4 <= en ? q3 : e; assign p=s; assign o=q4;
endmodule
