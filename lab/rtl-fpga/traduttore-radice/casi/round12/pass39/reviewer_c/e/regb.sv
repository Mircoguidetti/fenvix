// CSR block: byte strobes, W1C, RO, shadow, APB, unique case with functions, packed union
module regb(input pclk, input prst_n, input psel, penable, pwrite, input [7:0] paddr, input [31:0] pwdata, input [3:0] pstrb, output logic [31:0] prdata, output pready, output logic pslverr, input [7:0] ev, output irq, output logic [15:0] cfg_o, input [31:0] cntin);
 typedef struct packed {logic en; logic [2:0] md; logic [11:0] th; logic [15:0] ln;} c_t; typedef union packed {logic [31:0] w; c_t c; logic [3:0][7:0] b;} u_t; u_t ctl, sh; logic [7:0] st, ie; logic [31:0] scr [4]; logic [63:0] cnt;
 function automatic logic [31:0] mg(logic [31:0] o,n, logic [3:0] s); for (int i=0;i<4;i++) mg[i*8+:8]=s[i]?n[i*8+:8]:o[i*8+:8]; endfunction
 wire wr=psel&penable&pwrite, rd=psel&~penable&~pwrite; assign pready=1; assign irq=|(st&ie); assign cfg_o={sh.c.en,sh.c.md,sh.c.th}; 
 always_ff @(posedge pclk or negedge prst_n) if (!prst_n) begin ctl.w<=32'h0001_0000; sh<='0; st<=0; ie<=0; cnt<=0; prdata<=0; pslverr<=0; for (int i=0;i<4;i++) scr[i]<='0; end else begin
  st<=(st & ~(wr&&paddr==8'h08&&pstrb[0]?pwdata[7:0]:8'h0))|ev; cnt<=cnt+cntin; pslverr<=0; if (ctl.b[3][7]) sh<=ctl;
  if (wr) case (paddr) inside 8'h00: ctl.w<=mg(ctl.w,pwdata,pstrb); 8'h0c: if (pstrb[0]) ie<=pwdata[7:0]; [8'h10:8'h1f]: scr[paddr[3:2]]<=mg(scr[paddr[3:2]],pwdata,pstrb); 8'h08:; default: pslverr<=1; endcase
  if (rd) unique case (paddr) inside 8'h00: prdata<=ctl; 8'h04: prdata<=sh; 8'h08: prdata<=32'(st); 8'h0c: prdata<={24'h0,ie}; [8'h10:8'h1f]: prdata<=scr[paddr[3:2]]; 8'h20: prdata<=cnt[31:0]; 8'h24: prdata<=cnt[63:32]; default: prdata<=32'hdead_beef; endcase end
endmodule
