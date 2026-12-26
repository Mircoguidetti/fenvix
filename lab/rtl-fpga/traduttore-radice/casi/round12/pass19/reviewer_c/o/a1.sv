module t(input clk, input rst_n, input [7:0] d, input we, input [2:0] wa, ra, output reg [7:0] q, output full);
reg [7:0] m [0:7]; reg [3:0] wp, rp; assign full = (wp - rp) == 4'd8;
always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin wp <= 0; rp <= 0; end else begin if (we && !full) begin m[wp[2:0]] <= d; wp <= wp + 1; end if (wp != rp) begin q <= m[rp[2:0]]; rp <= rp + 1; end end
endmodule
