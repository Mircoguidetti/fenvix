// ping-pong: ordinary forms with an xor of the bank bit inside of a sum: every write is inside of the vector
module p1(input clk, we, input [2:0] a, input [31:0] d, output logic [511:0] b, output logic [255:0] c);
 always_ff @(posedge clk) begin if (we) b[(a^3'd1)*64+32 +: 32] <= d; if (we) c[(a^3'd4)*32 +: 32] <= d; if (we) c[{a^3'd4,5'd0} +: 16] <= d[15:0]; end
endmodule
