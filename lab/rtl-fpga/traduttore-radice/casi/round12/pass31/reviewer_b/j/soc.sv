// a small processor with its program in a memory of its own, that a port loads
module soc(input clk, input rst_n, input we, input [5:0] wa, input [31:0] wd, output logic [7:0] pc, output logic [31:0] res, output logic [31:0] acc);
 logic [31:0] im[64]; logic [31:0] x[32]; wire [31:0] i = im[pc[7:2]]; 
 wire [31:0] a = i[19:15]==0?0:x[i[19:15]], b = i[24:20]==0?0:x[i[24:20]]; wire [31:0] im12={{20{i[31]}},i[31:20]}; logic w;
 always_comb begin res='0; w=0; case(i[6:0])
   7'h13: begin w=1; case(i[14:12]) 0: res=a+im12; 4: res=a^im12; 6: res=a|im12; 7: res=a&im12; default: w=0; endcase end
   7'h33: begin w=1; case({i[31:25],i[14:12]}) {7'h00,3'd0}: res=a+b; {7'h20,3'd0}: res=a-b; {7'h00,3'd4}: res=a^b; {7'h00,3'd6}: res=a|b; {7'h00,3'd7}: res=a&b; {7'h01,3'd0}: res=a*b; default: w=0; endcase end
   default:; endcase end
 always_ff @(posedge clk) if(we) im[wa]<=wd;
 always_ff @(posedge clk) if(w && i[11:7]!=0) x[i[11:7]]<=res;
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin pc<=0; acc<=0; end else begin pc<=pc+8'd4; if(w) acc<=acc^res; end
endmodule
