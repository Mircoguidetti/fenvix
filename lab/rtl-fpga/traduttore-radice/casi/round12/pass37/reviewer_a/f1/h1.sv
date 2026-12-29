interface axis #(parameter int W=32, U=2)(input logic clk, rst_n); logic v, r; logic [W-1:0] d; logic [W/8-1:0] k; logic l; logic [U-1:0] u; modport m(output v,d,k,l,u, input r,clk,rst_n, import fire); modport s(input v,d,k,l,u,clk,rst_n, output r, import fire);
 function automatic logic fire(); return v&r; endfunction endinterface
package tp; typedef enum logic [2:0] {ADD=3'd1,SUB=3'd2,MAX=3'd4,MIN=3'd5} op_e; typedef struct packed {op_e op; logic [4:0] n; logic sat;} cmd_t; localparam cmd_t RST='{op:ADD,n:5'd3,default:'0};
 function automatic logic [31:0] lane(input cmd_t c, input logic [31:0] a,b); logic [31:0] o; for (int i=0;i<4;i++) begin logic signed [8:0] t; unique case (c.op) ADD: t=$signed(a[8*i+:8])+$signed(b[8*i+:8]); SUB: t=$signed(a[8*i+:8])-$signed(b[8*i+:8]); MAX: t=$signed(a[8*i+:8])>$signed(b[8*i+:8])?$signed(a[8*i+:8]):$signed(b[8*i+:8]); default: t=$signed(a[8*i+:8])<$signed(b[8*i+:8])?$signed(a[8*i+:8]):$signed(b[8*i+:8]); endcase
  o[8*i+:8]=c.sat&&t inside {[128:255]}?8'h7f:c.sat&&t<-128?8'h80:t[7:0]; end return o; endfunction endpackage
module lane_u import tp::*; (input cmd_t c, axis.s a, axis.s b, axis.m o); logic [31:0] q; logic v,l; logic [1:0] u; logic [3:0] k;
 assign a.r = b.v & (!v|o.r); assign b.r = a.v & (!v|o.r); assign o.v=v; assign o.d=q; assign o.l=l; assign o.u=u; assign o.k=k;
 always_ff @(posedge a.clk or negedge a.rst_n) if (!a.rst_n) begin v<=0; {l,u,k,q}<='0; end else if (a.fire()) begin v<=1; q<=lane(c,a.d,b.d); l<=a.l|b.l; u<=a.u^b.u; k<=a.k&b.k; end else if (o.r) v<=0; endmodule
module h1 import tp::*; (input logic clk,rst_n, input cmd_t c, input logic cwe, input logic av,bv, input logic [31:0] ad,bd, input logic al,bl, input logic [3:0] ak,bk, input logic [1:0] au,bu, output logic ar,br, output logic ov, output logic [31:0] od, output logic ol, output logic [3:0] ok, output logic [1:0] ou, input logic orr, output cmd_t cq);
 axis #(.W(32)) x[3](.clk,.rst_n); always_ff @(posedge clk or negedge rst_n) if (!rst_n) cq<=RST; else if (cwe) cq<=c;
 assign x[0].v=av; assign x[0].d=ad; assign x[0].l=al; assign x[0].k=ak; assign x[0].u=au; assign ar=x[0].r; assign x[1].v=bv; assign x[1].d=bd; assign x[1].l=bl; assign x[1].k=bk; assign x[1].u=bu; assign br=x[1].r;
 lane_u i(.c(cq),.a(x[0]),.b(x[1]),.o(x[2])); assign ov=x[2].v; assign od=x[2].d; assign ol=x[2].l; assign ok=x[2].k; assign ou=x[2].u; assign x[2].r=orr;
endmodule
