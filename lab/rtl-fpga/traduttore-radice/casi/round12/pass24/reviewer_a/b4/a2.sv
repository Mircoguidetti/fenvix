module a2(input clk, rst_n, input push, pop, input [7:0] d, output logic [7:0] q, output full, empty, output [2:0] cnt);
logic [7:0] mem [4]; logic [2:0] wp, rp; assign cnt = wp - rp; assign full = cnt == 4; assign empty = wp == rp; assign q = mem[rp[1:0]];
always_ff @(posedge clk or negedge rst_n) if (!rst_n) {wp, rp} <= '0; else begin if (push && !full) begin mem[wp[1:0]] <= d; wp <= wp + 1; end if (pop && !empty) rp <= rp + 1; end
endmodule
