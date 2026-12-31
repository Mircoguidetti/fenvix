// axi-lite to wishbone-like bridge with one-hot fsm
module t(input aclk, aresetn, input awvalid, wvalid, arvalid, bready, rready, input [5:0] awaddr, araddr, input [15:0] wdata, input [1:0] wstrb, output awready, wready, arready, output reg bvalid, rvalid, output reg [15:0] rdata, output reg [1:0] bresp, output cyc, we, output [5:0] adr, output [15:0] dat, output [1:0] sel, input ack, err, input [15:0] dati);
  localparam S_I=0, S_W=1, S_R=2, S_B=3, S_D=4; reg [4:0] s, n; reg aw_h, w_h; reg [5:0] aw, ar; reg [15:0] w; reg [1:0] st; reg last_r; reg [3:0] to;
  wire wgo = aw_h & w_h, tmo = &to;
  always @(*) begin n = 5'b0; case (1'b1) s[S_I]: if (wgo && (!arvalid || last_r)) n[S_W] = 1; else if (arvalid) n[S_R] = 1; else n[S_I] = 1;
     s[S_W]: if (ack|err|tmo) n[S_B]=1; else n[S_W]=1; s[S_R]: if (ack|err|tmo) n[S_D]=1; else n[S_R]=1;
     s[S_B]: if (bready) n[S_I]=1; else n[S_B]=1; s[S_D]: if (rready) n[S_I]=1; else n[S_D]=1; default: n[S_I]=1; endcase end
  assign awready=~aw_h, wready=~w_h, arready = s[S_I]&n[S_R], cyc=s[S_W]|s[S_R], we=s[S_W], adr = we?aw:ar, dat=w, sel=we?st:2'b11;
  always @(posedge aclk) if (!aresetn) begin s<=1; aw_h<=0; w_h<=0; bvalid<=0; rvalid<=0; last_r<=0; to<=0; end else begin s<=n; to <= cyc ? to+1 : 0;
     if (awvalid&awready) begin aw_h<=1; aw<=awaddr; end if (wvalid&wready) begin w_h<=1; w<=wdata; st<=wstrb; end
     if (arready) begin ar<=araddr; last_r<=1; end
     if (s[S_W]&n[S_B]) begin bvalid<=1; bresp <= err|tmo ? 2'b10 : 2'b00; aw_h<=0; w_h<=0; last_r<=0; end else if (bready) bvalid<=0;
     if (s[S_R]&n[S_D]) begin rvalid<=1; rdata <= ack ? dati : 16'hdead; end else if (rready) rvalid<=0; end
endmodule
//CLK=aclk=2
