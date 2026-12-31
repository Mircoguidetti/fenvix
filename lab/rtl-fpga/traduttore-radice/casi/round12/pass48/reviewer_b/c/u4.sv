// dual port ram true, read-first / write-first, different clocks, output reg enable
module tdp #(parameter W=8, D=16, parameter MODE="READ_FIRST")(input ca, cb, ena, enb, wea, web, rsta, input [3:0] aa, ab, input [W-1:0] da, db, output reg [W-1:0] qa, qb);
  reg [W-1:0] m[0:D-1]; reg [W-1:0] ra;
  generate if (MODE=="READ_FIRST") begin always @(posedge ca) if (ena) begin if (wea) m[aa] <= da; ra <= m[aa]; end end else begin always @(posedge ca) if (ena) begin if (wea) begin m[aa] <= da; ra <= da; end else ra <= m[aa]; end end endgenerate
  always @(posedge ca) if (rsta) qa <= 0; else qa <= ra; always @(posedge cb) if (enb) begin if (web) m[ab] <= db; qb <= m[ab]; end
endmodule
module t(input ca, cb, input [1:0] ena, enb, wea, input rsta, input [3:0] aa, ab, input [7:0] da, output [7:0] q0, q1, q2, q3);
  tdp u(.ca(ca), .cb(cb), .ena(ena[0]), .enb(enb[0]), .wea(wea[0]), .web(1'b0), .rsta(rsta), .aa(aa), .ab(ab), .da(da), .db(8'h0), .qa(q0), .qb(q1));
  tdp #(.MODE("WRITE_FIRST")) v(.ca(ca), .cb(cb), .ena(ena[1]), .enb(enb[1]), .wea(wea[1]), .web(1'b0), .rsta(rsta), .aa(aa), .ab(ab), .da(da), .db(8'h0), .qa(q2), .qb(q3));
endmodule
//CLK=ca=2,cb=6@1
