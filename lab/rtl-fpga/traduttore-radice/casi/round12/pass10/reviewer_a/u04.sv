// two clocks, pulse synchronizer, reset synchronizer, gated enable
module u04(input ca, cb, rn, input p, input [7:0] d, output reg [7:0] q, output o, output reg [3:0] cnt); reg t; reg [2:0] s; reg [1:0] ra, rb; reg [7:0] h; wire rsa = ra[1], rsb = rb[1];
 always @(posedge ca or negedge rn) if (!rn) ra <= 0; else ra <= {ra[0], 1'b1}; always @(posedge cb or negedge rn) if (!rn) rb <= 0; else rb <= {rb[0], 1'b1};
 always @(posedge ca or negedge rsa) if (!rsa) begin t <= 0; h <= 0; end else if (p) begin t <= ~t; h <= d; end
 always @(posedge cb or negedge rsb) if (!rsb) begin s <= 0; q <= 0; cnt <= 0; end else begin s <= {s[1:0], t}; if (o) begin q <= h; cnt <= cnt + 1; end end assign o = s[2] ^ s[1]; endmodule