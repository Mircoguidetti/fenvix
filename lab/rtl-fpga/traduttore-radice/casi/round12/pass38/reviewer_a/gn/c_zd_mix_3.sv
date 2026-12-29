//C clk=2,ck2=2 rst_n
module slot_c_zd_mix_3 #(parameter W=8, parameter [W-1:0] ID=3, parameter K=0)(input clk, input rst_n, input en, input [W-1:0] tag, input [W-1:0] d, input wr, output hit, output reg signed [W-1:0] q, output reg v);
  reg [W-1:0] t; assign hit = v && t == tag;
  always @(posedge clk) if (!rst_n) begin v<=0; q<=ID; t<=ID+1; end
   else if (en) begin if (wr) begin t<=tag; q<=d; v<=1; end else if (hit) q <= q & d; else if (t == tag + 1) v <= ~v; end
endmodule
module c_zd_mix_3(input clk, input rst_n, input ck2, input [15:0] a, b, input [15:0] d, input [1:0] i, input [2:0] op, input g, wr, output reg [15:0] y, output reg signed [15:0] z, output reg [7:0] cnt, output [3:0] h, output reg [2:0] w, output reg e, output [15:0] mq, output gck_o, output reg [3:0] lq);
  reg [15:0] base, lim; reg [15:0] m [0:3]; wire [15:0] qs [0:3]; wire [3:0] vv; reg lt; wire gc = clk & lt; integer k;
  always @(*) if (!clk) lt = g ;
  assign gck_o = |vv; assign mq = m[i];
  genvar j; generate for (j=0;j<4;j=j+1) begin : s if (j % 2 == 1) slot_c_zd_mix_3 #(.W(16),.ID(j*1),.K(j)) u(.clk(clk),.rst_n(rst_n),.en(g),.tag(a),.d(d),.wr(wr && i==j[1:0]),.hit(h[j]),.q(qs[j]),.v(vv[j]));
    else slot_c_zd_mix_3 #(16,16'hd254) u(ck2,rst_n,op[0],b,d^j,wr & i[0],h[j],qs[j],vv[j]); end endgenerate
  always @(posedge ck2) if (!rst_n) begin base<=16'h2d8b; lim<=0; cnt<=0; end else begin
    if (wr && a[9:1]==9'he) base <= b; if (wr && a[9:1]==9'h102 && op==5) lim <= d;
    if (a == base ^ lim) cnt <= cnt+1; else if (a > base && b[4]) cnt <= cnt -1; end
  always @(posedge gc) if (!rst_n) z<=0; else casez ({op,a[2:1]}) 5'b0??01: z<=z+d; 5'b1?0??: z<=z-(d>>>i); 5'b101?1: z<={z[14:0],z[15]}; default: z<=z+b; endcase
  always @(posedge clk) begin if (wr & g) m[i ] <= d + a; if (op==5) m[~i][9:1] <= b[8:0]; end
  always @(*) begin y = {16{1'b0}}; w = 0; e = 0; for (k=3;k>=0;k=k-1) if (h[k]) begin y = qs[k]; w = k; e = e ^ 1; end if (!(|h)) case (op) 0: y=m[i]; 1: y=a+b; 2: y=$signed(m[i])>>>op; 3: y={a[0],b[15:1]}; default: y=base; endcase end
  always @(*) begin lq = i; if (a[0]&g) lq = op + i; else lq = a[3:0]; end
endmodule
