// ring with bubble flow, 8 nodes, 128-bit, modports, param interface array; ready wires through mixed ring
interface ln #(parameter W=8)(input logic clk); logic v,r; logic [W-1:0] d; logic [2:0] a; modport i(input v,d,a,clk, output r); modport o(output v,d,a, input r,clk); endinterface
module nd #(parameter ID=0,W=8)(input rst, ln.i li, ln.o lo, input iv, input [2:0] ia, input [W-1:0] id, output ir, output logic ov, output logic [W-1:0] od);
 logic [W+3:0] b0,b1; logic v0,v1; wire me = v0 && b0[W+2:W]==ID; wire go=v0&~me&lo.r; wire pop=go|me;
 assign li.r=~v1; assign lo.v = go | (~v0 & iv); assign {lo.a,lo.d}= v0?b0[W+2:0]:{ia,id}; assign ir=~v0&lo.r;
 wire psh=li.v&li.r;
 always_ff @(posedge li.clk) begin if (rst) begin v0<=0;v1<=0;ov<=0; end else begin ov<=me; if (me) od<=b0[W-1:0];
   unique case ({psh,pop}) 2'b10: if (!v0) begin v0<=1; b0<={1'b0,li.a,li.d}; end else begin v1<=1; b1<={1'b0,li.a,li.d}; end 2'b01: begin v0<=v1; b0<=b1; v1<=0; end 2'b11: b0<={1'b0,li.a,li.d}; default:; endcase end end
endmodule
module noc #(parameter N=8,W=64)(input clk,rst, input [N-1:0] iv, input [N-1:0][2:0] ia, input [N-1:0][W-1:0] id, output [N-1:0] ir, output [N-1:0] ov, output [N-1:0][W-1:0] od);
 ln #(W) l [N](clk);
 for (genvar i=0;i<N;i++) begin nd #(i,W) n(rst,l[i],l[(i+1)%N],iv[i],ia[i],id[i],ir[i],ov[i],od[i]); end
endmodule
