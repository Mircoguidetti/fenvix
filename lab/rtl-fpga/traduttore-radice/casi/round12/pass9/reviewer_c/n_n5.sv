module n5(input clk, rst_n, input [2:0] ra, rb, wa, input we, input [15:0] d, output logic [31:0] dst, output logic [47:0] sq, output logic lt, output logic [15:0] mx, output logic [3:0] fl, output logic signed [31:0] s);
 logic [15:0] rf[8]; logic signed [15:0] sr[8]; always_ff @(posedge clk) if (we) begin rf[wa] <= d; sr[wa] <= ~d; end
 wire [16:0] sub = {1'b0,rf[ra]} - {1'b0,rf[rb]}; assign fl = {sub[16], sub[15], sub[15:0]==0, ^sub[7:0]};
 assign dst = rf[ra] > rf[rb] ? rf[ra] - rf[rb] : rf[rb] - rf[ra]; assign sq = 48'(rf[ra]) * 48'(rf[rb]) + 48'(d); assign lt = $signed(rf[ra]) < sr[rb]; assign mx = rf[ra] > rf[rb] ? rf[ra] : rf[rb];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= 0; else s <= s + sr[ra] * sr[rb];
endmodule
