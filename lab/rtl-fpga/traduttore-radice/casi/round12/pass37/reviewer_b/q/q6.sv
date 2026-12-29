// configurable CSR block w/ strobes, W1C, read mux, irq
module q6(input clk,rst_n,input psel,pen,pwr,input [7:0] pa,input [31:0] pwd,input [3:0] pstrb,output logic [31:0] prd,output prdy,output logic perr,input [7:0] ev,output irq);
 logic [31:0] ctl,cfg[4]; logic [7:0] sts,msk; wire w=psel&pen&pwr; function automatic [31:0] mg(input [31:0] o,n,input [3:0] s); for(int i=0;i<4;i++) mg[i*8+:8]=s[i]?n[i*8+:8]:o[i*8+:8]; endfunction
 always_ff @(posedge clk or negedge rst_n) if(!rst_n) begin ctl<=32'h1; msk<='0; sts<='0; for(int i=0;i<4;i++) cfg[i]<=32'(i)<<8; end else begin sts<=(sts|ev)&~((w&&pa==8'h08)?pwd[7:0]&{8{pstrb[0]}}:8'h0); if(w) casez(pa) 8'h00: ctl<=mg(ctl,pwd,pstrb); 8'h04: msk<=mg({24'b0,msk},pwd,pstrb); 8'h1?: cfg[pa[3:2]]<=mg(cfg[pa[3:2]],pwd,pstrb); default:; endcase end
 always_comb begin perr=0; case(pa) 8'h0:prd=ctl; 8'h4:prd=msk; 8'h8:prd=sts; 8'h10,8'h14,8'h18,8'h1c:prd=cfg[pa[3:2]]; default: begin prd='0; perr=psel; end endcase end assign prdy=1, irq=|(sts&msk);
endmodule
