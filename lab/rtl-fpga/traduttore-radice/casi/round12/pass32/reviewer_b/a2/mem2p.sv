module mem2p #(parameter A=10,D=36)(input clka,clkb, input wea,web,ena,enb, input [A-1:0] aa,ab, input [D-1:0] da,db, input [3:0] bea, output reg [D-1:0] qa,qb);
 (* ram_style="block" *) reg [D-1:0] m[(1<<A)-1:0]; integer i; always @(posedge clka) if(ena) begin for(i=0;i<4;i=i+1) if(wea&bea[i]) m[aa][i*9+:9]<=da[i*9+:9]; qa<=m[aa]; end
 always @(posedge clkb) if(enb) begin if(web) begin m[ab]<=db; qb<=db; end else qb<=m[ab]; end
endmodule
