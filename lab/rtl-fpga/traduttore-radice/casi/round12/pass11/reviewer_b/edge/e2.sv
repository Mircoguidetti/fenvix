// top=t clocks=clk=2,ck2=4
module dp #(parameter W=36, D=64, BE=4)(input ca, cb, ea, eb, input [BE-1:0] wa, wb, input [5:0] aa, ab, input [W-1:0] da, db, output logic [W-1:0] qa, qb);
 logic [BE-1:0][W/BE-1:0] m [0:D-1]; always_ff @(posedge ca) if (ea) begin for (int i=0;i<BE;i++) if (wa[i]) m[aa][i]<=da[i*9+:9]; qa<=m[aa]; end
 always_ff @(posedge cb) if (eb) begin for (int i=0;i<BE;i++) if (wb[i]) m[ab][i]<=db[i*9+:9]; qb<=m[ab]; end endmodule
module t(input clk, ck2, ea, eb, input [3:0] wa, wb, input [5:0] aa, ab, input [35:0] da, db, output [35:0] qa, qb); dp u(.ca(clk),.cb(ck2),.*); endmodule
