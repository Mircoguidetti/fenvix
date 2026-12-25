// top=top clocks=clk=2
module conv #(parameter IB=5, OB=8, W=8)(input clk, rst, input [IB-1:0][W-1:0] d, input [IB-1:0] k, input v, last, output rdy, output logic [OB-1:0][W-1:0] q, output logic [OB-1:0] qk, output logic qv, ql, input qr);
 logic [(IB+OB)*W-1:0] b, bn; logic [$clog2(IB+OB+1)-1:0] n, nn; logic l, ln; int unsigned c;
 always_comb begin bn=b; nn=n; ln=l; c=$countones(k); if (qv&&qr) begin bn = b >> (OB*W); nn = n>=OB ? n-OB : '0; if (n<=OB) ln=0; end if (v&&rdy) begin for (int i=0;i<IB;i++) if (i<c) bn[(nn+i)*W+:W]=d[i]; nn=nn+c[$bits(nn)-1:0]; ln=last; end end
 assign rdy = !l && (n<OB || (qr && n-OB+IB<=IB+OB && n>=OB)); assign qv = n>=OB || (l&&n!=0); assign ql=l&&n<=OB; assign q=b[OB*W-1:0]; always_comb for (int i=0;i<OB;i++) qk[i]=i<n;
 always_ff @(posedge clk or posedge rst) if (rst) begin b<='0; n<='0; l<=0; end else begin b<=bn; n<=nn; l<=ln; end
endmodule
module crc #(parameter [31:0] P=32'h04C11DB7)(input clk, rst, en, input [31:0] d, output [31:0] o); logic [31:0] c, db, cr; always_comb begin {<<8{db}}=d; {<<{cr}}=c; end function automatic [31:0] f(input [31:0] c, input [31:0] d); f=c; for (int i=31;i>=0;i--) f={f[30:0],1'b0}^((f[31]^d[i])?P:0); endfunction
 always_ff @(posedge clk) if (rst) c<='1; else if (en) c<=f(c,db); assign o=~cr; endmodule
module top(input clk, rst, input [4:0][7:0] d, input [4:0] k, input v, last, qr, output [7:0][7:0] q, output [7:0] qk, output rdy, qv, ql, output [31:0] c); conv u(.*); crc y(clk,rst,qv&qr,q[3:0],c); endmodule
