// tagged CAM + LRU, wildcard equality, inside ranges
module f2(input clk,rst,input v,wr,input [11:0] a,input [31:0] d,output logic hit,output logic [31:0] q,output logic [1:0] way,output logic rng);
 logic [7:0] tg[4][4]; logic [3:0][3:0] vl; logic [31:0] dt[16]; logic [3:0][2:0] plru; logic [3:0] h; wire [1:0] s=a[3:2];
 always_comb begin for(int w=0;w<4;w++) h[w]=vl[s][w]&&tg[s][w]==a[11:4]; hit=v&|h; way= hit?{h[3]|h[2],h[3]|h[1]}:plru[s][0]?{1'b1,plru[s][2]}:{1'b0,plru[s][1]}; q=dt[{s,way}]; rng=a inside {[12'h100:12'h1ff],12'h7?3,12'hABC}; end
 always_ff @(posedge clk) if(rst) begin vl<='0; plru<='0; end else if(v) begin plru[s][0]<=~way[1]; if(way[1]) plru[s][2]<=~way[0]; else plru[s][1]<=~way[0]; if(wr) begin dt[{s,way}]<=d; tg[s][way]<=a[11:4]; vl[s][way]<=1; end end
endmodule
