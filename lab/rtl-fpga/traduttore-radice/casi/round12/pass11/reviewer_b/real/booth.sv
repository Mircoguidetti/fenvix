// top=top clocks=clk=2
module csa #(W=66)(input [W-1:0] a,b,c, output [W-1:0] s, y); assign s=a^b^c; assign y={((a&b)|(a&c)|(b&c)),1'b0}; endmodule
module booth(input [31:0] a, b, input sa, sb, output logic [65:0] s, c); wire signed [32:0] x={sa&a[31],a}; wire [34:0] y={{2{sb&b[31]}},b,1'b0}; logic [16:0][65:0] pp; logic [65:0] cor;
 always_comb begin cor='0; for (int i=0;i<17;i++) begin logic [33:0] p; logic n; n=0; case (y[2*i+:3]) 3'b000,3'b111: p='0; 3'b001,3'b010: p=34'(x); 3'b011: p=34'(x)<<1; 3'b100: begin p=~(34'(x)<<1); n=1; end default: begin p=~34'(x); n=1; end endcase pp[i]=66'(signed'(p))<<(2*i); cor[2*i]=n; end end
 function automatic [131:0] fa(input [65:0] a,b,c); return {a^b^c, ((a&b)|(a&c)|(b&c))<<1}; endfunction
 always_comb begin logic [65:0] ss, cc; ss=pp[0]; cc=cor; for (int i=1;i<17;i++) {ss,cc}=fa(ss,cc,pp[i]); s=ss; c=cc; end endmodule
module top(input clk, en, input [31:0] a,b, input sa,sb, output logic [63:0] p, output logic [65:0] acc, input clr); logic [65:0] s,c,sq,cq; booth u(.*); wire [65:0] x,y; csa v(sq,cq,acc,x,y); always_ff @(posedge clk) if (en) begin sq<=s; cq<=c; p<=64'(sq+cq); acc<=clr?'0:x+y; end endmodule
