module d14(input tck, trst_n, tms, tdi, output reg tdo, output [7:0] ir, output reg [15:0] dr_u);
 typedef enum logic [3:0] {TLR=15,RTI=12,SDR=7,CDR=6,SHDR=2,E1DR=1,PDR=3,E2DR=0,UDR=5,SIR=4,CIR=14,SHIR=10,E1IR=9,PIR=11,E2IR=8,UIR=13} st_e; st_e s; reg [7:0] irs, irl; reg [15:0] drs; reg byp;
 always_ff @(posedge tck or negedge trst_n) if(!trst_n) s<=TLR; else case(s) TLR:s<=tms?TLR:RTI; RTI:s<=tms?SDR:RTI; SDR:s<=tms?SIR:CDR; CDR:s<=tms?E1DR:SHDR; SHDR:s<=tms?E1DR:SHDR; E1DR:s<=tms?UDR:PDR; PDR:s<=tms?E2DR:PDR; E2DR:s<=tms?UDR:SHDR; UDR:s<=tms?SDR:RTI; SIR:s<=tms?TLR:CIR; CIR:s<=tms?E1IR:SHIR; SHIR:s<=tms?E1IR:SHIR; E1IR:s<=tms?UIR:PIR; PIR:s<=tms?E2IR:PIR; E2IR:s<=tms?UIR:SHIR; UIR:s<=tms?SDR:RTI; endcase
 always @(posedge tck) begin if (s==CIR) irs<=8'h01; else if (s==SHIR) irs<={tdi,irs[7:1]}; if (s==CDR) begin drs<=dr_u; byp<=0; end else if (s==SHDR) begin if (irl==8'h5a) drs<={tdi,drs[15:1]}; byp<=tdi; end end
 always @(negedge tck or negedge trst_n) if(!trst_n) begin irl<=8'hff; dr_u<=0; tdo<=0; end else begin if (s==TLR) irl<=8'hff; else if (s==UIR) irl<=irs; if (s==UDR && irl==8'h5a) dr_u<=drs; tdo <= s==SHIR?irs[0]:(irl==8'h5a ?drs[0]:byp); end assign ir=irl;
endmodule
