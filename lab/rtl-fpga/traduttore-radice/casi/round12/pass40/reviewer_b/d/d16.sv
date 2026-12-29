module icg(input CK,E,TE, output Q); logic en; always_latch if (~CK) en <= E|TE; assign Q=CK&en; endmodule
module d16(input clk, rst_n, input cs, we, te, input [4:0] a, input [63:0] d, input [7:0] bw, output logic [63:0] q, output logic [15:0] n);
 wire gw,gr; icg u0(clk,cs&we,te,gw), u1(clk,cs&~we,te,gr); logic [63:0] m [32]; wire [63:0] bm; for (genvar i=0;i<8;i++) assign bm[i*8+:8]={8{bw[i]}};
 always_ff @(posedge gw) m[a] <= (m[a]&~bm)|(d&bm); always_ff @(posedge gr or negedge rst_n) if(!rst_n) q<='0; else q<=m[a]; always_ff @(posedge gw or negedge rst_n) if(!rst_n) n<='0; else n<=n+$countones(bw);
endmodule
