// crossbar with round robin arbiters, credits
module rr #(parameter N=4)(input clk, rst, input [N-1:0] req, input adv, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] idx);
 logic [N-1:0] mask; wire [N-1:0] mreq = req & mask; wire [N-1:0] g0 = req & (~req + 1'b1), g1 = mreq & -mreq;
 assign gnt = |mreq ? g1 : g0;
 always_comb begin idx='0; for (int i=0;i<N;i++) idx |= {$clog2(N){gnt[i]}} & i[$clog2(N)-1:0]; end
 always_ff @(posedge clk) if (rst) mask<='1; else if (adv && |req) mask <= ~((gnt-1'b1)|gnt);
endmodule
module b02 #(parameter N=4,W=9)(input clk, rst, input [N-1:0] iv, input [N-1:0][1:0] dst, input [N-1:0][W-1:0] id, output [N-1:0] ir, output logic [N-1:0] ov, output logic [N-1:0][W-1:0] od, input [N-1:0] cr);
 logic [N-1:0][N-1:0] req, gnt, tgnt; logic [N-1:0][1:0] ix; logic [N-1:0][2:0] cred;
 for (genvar o=0;o<N;o++) begin:O for (genvar i=0;i<N;i++) begin:I assign req[o][i]=iv[i] && dst[i]==o; assign tgnt[i][o]=gnt[o][i]&&cred[o]!=0; end
  rr #(N) a(.clk,.rst,.req(req[o]),.adv(cred[o]!=0),.gnt(gnt[o]),.idx(ix[o]));
  always_ff @(posedge clk) if (rst) begin cred[o]<=3'd4; ov[o]<=0; end else begin ov[o] <= |req[o] && cred[o]!=0; if (|req[o]&&cred[o]!=0) od[o]<=id[ix[o]];
   case ({|req[o]&&cred[o]!=0, cr[o]}) 2'b10: cred[o]<=cred[o]-1; 2'b01: if(cred[o]!=4) cred[o]<=cred[o]+1; default:; endcase end end
 for (genvar i=0;i<N;i++) assign ir[i]=|tgnt[i];
endmodule
