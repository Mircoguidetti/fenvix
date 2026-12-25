module b1(input clk, input [2:0] ra, rb, wa, input we, input [15:0] d, input [6:0] op, output logic [7:0] flags, output logic [7:0] cnt, output logic [31:0] m);
 logic [15:0] rf[8]; always_ff @(posedge clk) if (we) rf[wa] <= d;
 int diff; always_comb diff = rf[ra] - rf[rb]; assign flags = {op, diff[31]};
 always_ff @(posedge clk) cnt <= cnt + {7'b0, we}; assign m = d * op;
endmodule
