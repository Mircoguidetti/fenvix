// lfsr ring, wire depends on registers of the same vector, two clocks edges
module mx2(input clk, input rst, input [7:0] d, output [7:0] q, output [15:0] s);
 logic [15:0] v; assign v[0] = v[15]^v[13]^d[0]; assign v[9:8] = v[7:6]^d[2:1];
 always_ff @(posedge clk) if (rst) v[7:1] <= '1; else v[7:1] <= v[6:0];
 always_ff @(negedge clk) if (rst) v[15:10] <= '1; else v[15:10] <= v[14:9];
 assign q = v[11:4]; assign s = v;
endmodule
