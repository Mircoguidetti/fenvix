// jtag-like tap on tck, shift dr on negedge, capture into clk domain, boundary cells
module t(input tck, clk, trst_n, tms, tdi, input [7:0] pin, output reg tdo, output [7:0] po, output reg [7:0] cfg, input test);
 localparam TLR=4'hf,RTI=4'hc,SDS=4'h7,CDR=4'h6,SHD=4'h2,E1D=4'h1,PD=4'h3,E2D=4'h0,UDR=4'h5,SIS=4'h4,CIR=4'he,SHI=4'ha,E1I=4'h9,PI=4'hb,E2I=4'h8,UIR=4'hd; reg [3:0] s; reg [2:0] ir, irs; reg [7:0] dr, up; reg by; reg [1:0] sy; reg tg, tq;
 always @(posedge tck or negedge trst_n) if (!trst_n) s<=TLR; else case (s) TLR: s<=tms?TLR:RTI; RTI: s<=tms?SDS:RTI; SDS: s<=tms?SIS:CDR; CDR: s<=tms?E1D:SHD; SHD: s<=tms?E1D:SHD; E1D: s<=tms?UDR:PD; PD: s<=tms?E2D:PD; E2D: s<=tms?UDR:SHD; UDR: s<=tms?SDS:RTI; SIS: s<=tms?TLR:CIR; CIR: s<=tms?E1I:SHI; SHI: s<=tms?E1I:SHI; E1I: s<=tms?UIR:PI; PI: s<=tms?E2I:PI; E2I: s<=tms?UIR:SHI; UIR: s<=tms?SDS:RTI; endcase
 always @(posedge tck) begin if (s==CIR) irs<=3'b101; else if (s==SHI) irs<={tdi,irs[2:1]}; if (s==CDR) begin dr <= ir==1 ? pin : 8'ha5; by<=0; end else if (s==SHD) begin dr<={tdi,dr[7:1]}; by<=tdi; end end
 always @(negedge tck or negedge trst_n) if (!trst_n) begin ir<=3'b111; up<=0; tdo<=0; tg<=0; end else begin if (s==UIR) ir<=irs; if (s==UDR && ir==1) begin up<=dr; tg<=~tg; end tdo <= s==SHI ? irs[0] : ir==3'b111 ? by : dr[0]; end
 assign po = test ? up : pin; always @(posedge clk) begin {tq,sy} <= {sy[1],sy[0],tg}; if (tq^sy[1]) cfg<=up; end endmodule
//CLK=tck=4@1,clk=2
