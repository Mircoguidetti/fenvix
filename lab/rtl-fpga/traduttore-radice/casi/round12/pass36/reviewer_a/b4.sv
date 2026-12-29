// register file with csr, bus write strobe, $unsigned, casez priority, ram with bypass, 2D packed
module b4(input logic clk, rst, input logic [7:0] ad, input logic wr, rd, input logic [3:0] st, input logic [31:0] wd, output logic [31:0] rdq, output logic irq);
 logic [31:0] csr [6]; logic [3:0][7:0] ctl; logic [31:0] mk; always_comb for (int i=0;i<4;i++) mk[i*8+:8]={8{st[i]}};
 function automatic logic [31:0] mrg(input logic [31:0] o, n, m); return (o&~m)|(n&m); endfunction
 always_ff @(posedge clk) begin if (rst) begin foreach (csr[i]) csr[i]<=32'(i*17); ctl<='{8'h1,8'h2,8'h3,8'h4}; rdq<=0; irq<=0; end
  else begin csr[5]<=csr[5]+1; if (wr) casez (ad) 8'b0000_????: if (ad[3:0]<6) csr[ad[2:0]]<=mrg(csr[ad[2:0]],wd,mk); 8'b0001_00??: ctl[ad[1:0]]<=wd[7:0]; 8'b0001_01??: csr[4][ad[1:0]*8+:8]<=wd[15:8]; default: ; endcase
   if (rd) rdq <= ad[7:4]==0 ? (ad[3:0]<6 ? csr[ad[2:0]] : 32'hdead_beef) : {ctl[3],ctl[2],ctl[1],ctl[0]}; irq<=|(csr[1]&csr[2])||csr[5]==csr[3]; end end endmodule
