// async reset/set, two edges, enable chains, ripple counter, latch based register file with write pulse
module e04 (input ck, rn, sn, input we, input [1:0] wa, ra, input [7:0] d, output [7:0] q, output reg [3:0] sr, output [3:0] rip, output reg [1:0] dd);
  reg [7:0] rf [0:3]; reg web; reg [1:0] wab; reg [7:0] db; integer k;
  always @(posedge ck) begin web <= we; wab <= wa; db <= d; end
  always @(ck or web or wab or db) if (!ck && web) rf[wab] = db;
  assign q = rf[ra];
  always @(posedge ck or negedge rn or negedge sn) if (!rn) sr <= 4'h0; else if (!sn) sr <= 4'hf; else sr <= {sr[2:0], d[0]};
  genvar g; wire [4:0] c; assign c[0] = ck; generate for (g = 0; g < 4; g = g + 1) begin : r reg t; always @(negedge c[g] or negedge rn) if (!rn) t <= 0; else t <= ~t; assign c[g+1] = t; assign rip[g] = t; end endgenerate
  always @(posedge ck) dd[0] <= d[1]; always @(negedge ck) dd[1] <= dd[0];
endmodule
