// cdc handshake with toggles and data hold, pulse sync, reset sync
module t(input ca, cb, rst, input go, input [7:0] d, output reg ack, output reg [7:0] q, output reg qv, output busy);
  reg ta, tb; reg [2:0] sa, sb; reg [7:0] h; reg ra1, ra2, rb1, rb2;
  always @(posedge ca or posedge rst) if (rst) {ra2,ra1} <= 2'b11; else {ra2,ra1} <= {ra1,1'b0};
  always @(posedge cb or posedge rst) if (rst) {rb2,rb1} <= 2'b11; else {rb2,rb1} <= {rb1,1'b0};
  assign busy = ta ^ sa[2];
  always @(posedge ca or posedge ra2) if (ra2) begin ta <= 0; sa <= 0; ack <= 0; h <= 0; end else begin sa <= {sa[1:0], tb}; ack <= sa[2]^sa[1]; if (go & ~busy) begin ta <= ~ta; h <= d; end end
  always @(posedge cb or posedge rb2) if (rb2) begin tb <= 0; sb <= 0; q <= 0; qv <= 0; end else begin sb <= {sb[1:0], ta}; qv <= 0; if (sb[2]!=sb[1]) begin q <= h; qv <= 1; tb <= sb[1]; end end
endmodule
//CLK=ca=2,cb=6@1
