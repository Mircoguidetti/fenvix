// scan + jtag like fsm, one-hot enum, clock divider by 3 with glitch-free or
module t(input tck, trst_n, tms, tdi, input [7:0] pi, output logic tdo, output logic [7:0] po, output logic [3:0] st);
 typedef enum logic [3:0] {TLR=15,RTI=12,SDR=7,CDR=6,SHD=2,E1D=1,PDR=3,E2D=0,UDR=5,SIR=4,CIR=14,SHI=10,E1I=9,PIR=11,E2I=8,UIR=13} s_t; s_t s; logic [7:0] dr; logic [3:0] ir, isr; logic by;
 always_ff @(posedge tck or negedge trst_n) if (!trst_n) s<=TLR; else unique case (s) TLR: s<=tms?TLR:RTI; RTI,UDR,UIR: s<=tms?SDR:RTI; SDR: s<=tms?SIR:CDR; CDR,SHD: s<=tms?E1D:SHD; E1D: s<=tms?UDR:PDR; PDR: s<=tms?E2D:PDR; E2D: s<=tms?UDR:SHD; SIR: s<=tms?TLR:CIR; CIR,SHI: s<=tms?E1I:SHI; E1I: s<=tms?UIR:PIR; PIR: s<=tms?E2I:PIR; E2I: s<=tms?UIR:SHI; endcase
 always_ff @(posedge tck) begin if (s==CDR) begin dr<=pi; by<=0; end else if (s==SHD) begin if (ir==1) dr<={tdi,dr[7:1]}; else by<=tdi; end if (s==CIR) isr<=4'b0001; else if (s==SHI) isr<={tdi,isr[3:1]}; end
 always_ff @(negedge tck or negedge trst_n) if (!trst_n) begin ir<=4'hf; po<='0; tdo<=0; end else begin if (s==UIR) ir<=isr; if (s==UDR && ir==1) po<=dr; tdo <= s==SHI ? isr[0] : ir==1 ? dr[0] : by; end assign st=s;
endmodule
