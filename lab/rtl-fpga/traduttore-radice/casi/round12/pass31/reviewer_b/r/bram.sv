module bram #(parameter D=1024,W=36,B=9)(input ca, input cb, input ena, enb, input [W/B-1:0] wa, wb, input [$clog2(D)-1:0] aa, ab, input [W-1:0] da, db, output logic [W-1:0] qa, qb);
 (* ram_style="block" *) logic [W-1:0] m[0:D-1]; integer i,j;
 always @(posedge ca) if(ena) begin for(i=0;i<W/B;i=i+1) if(wa[i]) m[aa][i*B +: B]<=da[i*B +: B]; qa<=m[aa]; end
 always @(posedge cb) if(enb) begin qb<=m[ab]; end
endmodule
