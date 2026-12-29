interface mif; logic req,gnt; modport mst(output req,input gnt); modport slv(input req,output gnt); endinterface
module n5(input logic x, input logic [1:0] r, output logic [1:0] g); mif b[2](); 
 for (genvar i=0;i<2;i++) begin:h assign b[i].gnt=b[i].req; always_comb if (x) begin b[i].req=r[1-i]; g[i]=b[1-i].gnt; end else begin b[i].req=r[i]; g[i]=b[i].gnt; end end endmodule
