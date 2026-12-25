module tap(input tck, tms, tdi, trst_n, output reg tdo, output [3:0] st, output reg [3:0] ir, output reg [7:0] dr);
  localparam TLR=0, RTI=1, SDS=2, CDR=3, SDR=4, E1D=5, PDR=6, E2D=7, UDR=8, SIS=9, CIR=10, SIR=11, E1I=12, PIR=13, E2I=14, UIR=15;
  reg [3:0] s, n, irs; reg [7:0] drs; reg byp; assign st = s;
  always @(s or tms) case (s) TLR: n = tms ? TLR : RTI; RTI: n = tms ? SDS : RTI; SDS: n = tms ? SIS : CDR; CDR: n = tms ? E1D : SDR; SDR: n = tms ? E1D : SDR; E1D: n = tms ? UDR : PDR; PDR: n = tms ? E2D : PDR; E2D: n = tms ? UDR : SDR; UDR: n = tms ? SDS : RTI; SIS: n = tms ? TLR : CIR; CIR: n = tms ? E1I : SIR; SIR: n = tms ? E1I : SIR; E1I: n = tms ? UIR : PIR; PIR: n = tms ? E2I : PIR; E2I: n = tms ? UIR : SIR; UIR: n = tms ? SDS : RTI; endcase
  always @(posedge tck or negedge trst_n) if (!trst_n) s <= TLR; else s <= n;
  always @(posedge tck) case (s) CIR: irs <= 4'b0101; SIR: irs <= {tdi, irs[3:1]}; CDR: begin drs <= dr ^ 8'h5a; byp <= 0; end SDR: if (ir == 4'hf) byp <= tdi; else drs <= {tdi, drs[7:1]}; endcase
  always @(negedge tck or negedge trst_n) if (!trst_n) begin ir <= 4'hf; dr <= 0; tdo <= 0; end else begin if (s == TLR) ir <= 4'hf; else if (s == UIR) ir <= irs; if (s == UDR && ir != 4'hf) dr <= drs; tdo <= s == SIR ? irs[0] : s == SDR ? (ir == 4'hf ? byp : drs[0]) : 1'b0; end
endmodule
