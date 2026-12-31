// JTAG TAP + scan register + debug bus in another clock
module e05(input tck, trst_n, tms, tdi, output reg tdo, input clk, rst_n, output reg [15:0] dbg, output reg upd, input [15:0] cap);
  localparam TLR=0, RTI=1, SDS=2, CDR=3, SHD=4, E1D=5, PDR=6, E2D=7, UDR=8, SIS=9, CIR=10, SHI=11, E1I=12, PIR=13, E2I=14, UIR=15; reg [3:0] s; reg [3:0] ir, irs; reg [15:0] dr; reg by; reg tg; reg [15:0] hold;
  always @(posedge tck or negedge trst_n) if (!trst_n) s <= TLR; else case (s) TLR: s <= tms ? TLR : RTI; RTI, UDR, UIR: s <= tms ? SDS : RTI; SDS: s <= tms ? SIS : CDR; CDR, SHD: s <= tms ? E1D : SHD; E1D: s <= tms ? UDR : PDR; PDR: s <= tms ? E2D : PDR; E2D: s <= tms ? UDR : SHD; SIS: s <= tms ? TLR : CIR; CIR, SHI: s <= tms ? E1I : SHI; E1I: s <= tms ? UIR : PIR; PIR: s <= tms ? E2I : PIR; E2I: s <= tms ? UIR : SHI; endcase
  always @(posedge tck) begin if (s == CIR) irs <= 4'b0101; else if (s == SHI) irs <= {tdi, irs[3:1]}; if (s == CDR) begin dr <= ir == 4'h2 ? cap : 16'h1234; by <= 0; end else if (s == SHD) begin dr <= {tdi, dr[15:1]}; by <= tdi; end end
  always @(negedge tck or negedge trst_n) if (!trst_n) begin ir <= 4'h1; tg <= 0; tdo <= 0; end else begin if (s == TLR) ir <= 4'h1; else if (s == UIR) ir <= irs; if (s == UDR && ir == 4'h3) begin tg <= ~tg; hold <= dr; end tdo <= s == SHI ? irs[0] : &ir ? by : dr[0]; end
  reg [2:0] sy; always @(posedge clk or negedge rst_n) if (!rst_n) begin sy <= 0; dbg <= 0; upd <= 0; end else begin sy <= {sy[1:0], tg}; upd <= ^sy[2:1]; if (^sy[2:1]) dbg <= hold; end
endmodule
